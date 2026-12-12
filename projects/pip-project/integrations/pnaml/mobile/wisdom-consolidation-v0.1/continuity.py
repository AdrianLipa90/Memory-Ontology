#!/usr/bin/env python3
"""Checkpoint consumer of existing NOEMA tick. No oscillator or memory writer."""
import argparse, fcntl, json, os, pathlib, subprocess, tempfile, time, uuid
from contextlib import contextmanager

ROOT = pathlib.Path('/dev/shm/ciel_noema')
SCHEMA = 'noema.continuity/v0.1'

def load(p):
    return json.loads(p.read_text())

def atomic(p, obj):
    fd, name = tempfile.mkstemp(dir=p.parent, prefix='.checkpoint-')
    try:
        with os.fdopen(fd, 'w') as f:
            json.dump(obj, f, sort_keys=True, indent=2); f.write('\n'); f.flush(); os.fsync(f.fileno())
        os.replace(name, p)
        d = os.open(p.parent, os.O_DIRECTORY)
        try: os.fsync(d)
        finally: os.close(d)
    finally:
        if os.path.exists(name): os.unlink(name)

@contextmanager
def locked(p):
    p.parent.mkdir(parents=True, exist_ok=True)
    with open(str(p)+'.lock','a') as f:
        fcntl.flock(f, fcntl.LOCK_EX)
        yield

def source(root=ROOT):
    # Source receipt and status are separate atomic publications. Match their sequence.
    for _ in range(20):
        a=load(root/'tether_runtime_status.json'); r=load(root/'receipts/tether_latest.json'); b=load(root/'tether_runtime_status.json')
        if (a['pid'],a['seq']) != (b['pid'],b['seq']) or (a['pid'],a['seq']) != (r['runtime_pid'],r['seq']):
            time.sleep(.01); continue
        if a['schema']!='noema.tether-runtime-status/v1' or a['status']!='ACTIVE' or not 0 <= time.time_ns()-a['heartbeat_ns'] <= 2_000_000_000: raise ValueError('clock stale or inactive')
        pid=int(a['pid']); proc=pathlib.Path('/proc')/str(pid)
        args=(proc/'cmdline').read_bytes()
        if b'noema_tether_runtime.py' not in args or os.fsencode(root) not in args: raise ValueError('source identity mismatch')
        start=(proc/'stat').read_text().rsplit(')',1)[1].split()[19]
        boot=pathlib.Path('/proc/sys/kernel/random/boot_id').read_text().strip()
        seq=int(a['seq']); tick=int(r['surface_tick'])
        if min(seq,tick)<0: raise ValueError('negative clock')
        return {'owner':f'{boot}:{pid}:{start}', 'seq':seq,'tick':tick,'heartbeat_ns':a['heartbeat_ns'], 'phase_2pi':None,'phase_4pi':None}
    raise ValueError('clock publication did not converge')

def initial(system):
    if not isinstance(system,str) or not system: raise ValueError('system id required')
    return {'schema':SCHEMA,'system':system,'worker':None,'worker_runs':0,'epoch':0,'last':None,'interruptions':[],'queue':[], 'commits':[]}

def observe(s, obs):
    old=s['last']; change=None
    if old is None: s['epoch']=1; change='FIRST_OBSERVATION'
    elif old['owner']!=obs['owner'] or obs['seq']<old['seq'] or obs['tick']<old['tick']:
        s['epoch']+=1; change='SOURCE_RESTART_OR_RESET'
        s['interruptions'].append({'previous':old,'next':obs,'cause':'UNKNOWN','epoch':s['epoch']})
    elif obs['seq']==old['seq']:
        if obs['tick']!=old['tick']: raise ValueError('inconsistent duplicate')
        return 'DUPLICATE'
    else:
        change='ADVANCE'
        if obs['seq']>old['seq']+1:
            s['interruptions'].append({'previous':old,'next':obs,'cause':'UNOBSERVED_INTERVAL_NOT_PROVEN_OUTAGE','epoch':s['epoch'],'unobserved_sequences':obs['seq']-old['seq']-1})
    s['last']=obs
    return change

def enqueue(s, jobs):
    for j in jobs:
        if set(j)!= {'id','kind','priority','bundle'} or j['kind']!='library_review' or type(j['priority']) is not int or not all(isinstance(j[k],str) and j[k] for k in ('id','bundle')): raise ValueError('invalid job')
        prior=next((x for x in s['queue'] if x['id']==j['id']),None)
        if prior:
            if any(prior[k]!=j[k] for k in j): raise ValueError('conflicting job id')
            continue
        s['queue'].append({**j,'state':'PENDING','attempts':0})

def run(checkpoint, system, jobs, execute, clock=source, budget=1, crash=False, worker_id=None, selector=None):
    if not 1<=budget<=8: raise ValueError('budget must be 1..8')
    with locked(checkpoint):
        s=load(checkpoint) if checkpoint.exists() else initial(system)
        if s['schema']!=SCHEMA or s['system']!=system: raise ValueError('checkpoint identity mismatch')
        prev=s['worker']; worker_id=worker_id or str(uuid.uuid4())
        if not prev or prev['id']!=worker_id:
            s['worker']={'id':worker_id,'previous':prev['id'] if prev else None}; s['worker_runs']+=1
        for j in s['queue']:
            if j['state']=='RUNNING': j['state']='PENDING'; j['recovery']='PREVIOUS_ATTEMPT_UNCOMMITTED_CAUSE_UNKNOWN'
        enqueue(s,jobs)
        obs=clock(); event=observe(s,obs); atomic(checkpoint,s)
        if event=='DUPLICATE': return s,event
        pending=sorted((j for j in s['queue'] if j['state']=='PENDING'),key=lambda j:(-j['priority'],j['id']))
        if pending and selector is not None:
            selected, proposal = selector(pending, obs)
            if not isinstance(selected,list) or len({j['id'] for j in selected})!=len(selected) or any(j not in pending for j in selected): raise ValueError('invalid proposal selection')
            s['last_proposal']=proposal
            atomic(checkpoint,s)
            pending=selected
        if pending:
            bundle=pending[0]['bundle']
            # Priority chooses bundle, budget bounds work; no claim of optimality.
            for j in [j for j in pending if j['bundle']==bundle][:budget]:
                j['state']='RUNNING'; j['attempts']+=1; atomic(checkpoint,s)
                result=execute(j)
                if crash: os._exit(77)  # explicit test injection, never exposed in normal CLI
                if not isinstance(result,dict) or type(result.get('exit')) is not int: raise ValueError('invalid receipt')
                j['state']='DONE' if result['exit']==0 else 'FAILED'
                s['commits'].append({'job':j['id'],'epoch':s['epoch'],'seq':obs['seq'],'worker':s['worker']['id'],'result':result})
                atomic(checkpoint,s)
        return s,event

def library_executor(directory):
    directory=directory.resolve()
    def execute(j):
        # Existing adapter, fixed read-only program; never arbitrary task commands.
        p=subprocess.run(['node','test-library-review.mjs','host-input.json'],cwd=directory,capture_output=True,text=True,timeout=30)
        return {'exit':p.returncode,'stdout':p.stdout,'stderr':p.stderr,'scope':'LOCAL_LIBRARY_REVIEW_READ_ONLY'}
    return execute

def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--checkpoint',type=pathlib.Path,required=True); ap.add_argument('--system',required=True); ap.add_argument('--library-adapter',type=pathlib.Path,required=True); ap.add_argument('--jobs',type=pathlib.Path); ap.add_argument('--budget',type=int,default=1); ap.add_argument('--ticks',type=int,default=1)
    a=ap.parse_args(); worker_id=str(uuid.uuid4()); jobs=load(a.jobs) if a.jobs else []; execute=library_executor(a.library_adapter)
    if not 1<=a.ticks<=32: ap.error('ticks must be 1..32')
    count=0; deadline=time.monotonic()+max(5,a.ticks*2)
    while count<a.ticks:
        if time.monotonic()>deadline: raise RuntimeError('source tick timeout')
        s,event=run(a.checkpoint,a.system,jobs,execute,budget=a.budget,worker_id=worker_id)
        if event!='DUPLICATE': count+=1
        if count<a.ticks: time.sleep(.05)
    print(json.dumps({'event':event,'system':s['system'],'worker':s['worker'],'worker_runs':s['worker_runs'],'epoch':s['epoch'],'last':s['last'],'queue':s['queue'],'commit_count':len(s['commits'])},indent=2))
if __name__=='__main__': main()
