#!/usr/bin/env python3
"""Bounded local bridge: existing REVIEW, native FORESIGHT, RDSS finite action, continuity.
Not autonomous service or native geometry binding to Hotel occurrences."""
import argparse, hashlib, json, pathlib, subprocess, tempfile, time, uuid
from continuity import run, source
from rdss_sector import action

SLOTS=('a-pnterm','b-direct')
# These slots are labels in the finite native witness, not actual Hotel routes.
# Explicit, uncalibrated proposal priorities for evidence checks, not memory facts.
CLUES={'REQUIRE_EXECUTION_RECEIPT':100,'PROPOSE_EVIDENCE_CHECK':50}

def digest(p): return hashlib.sha256(p.read_bytes()).hexdigest()

def review(adapter, ref):
    request=lambda i,name,args: {'jsonrpc':'2.0','id':i,'method':'tools/call','params':{'name':name,'arguments':args}}
    messages=[request(1,'pnaml_library_boot',{}),request(2,'pnaml_library_review',ref)]
    p=subprocess.run(['node','mcp-library-port.mjs','host-input.json'],cwd=adapter,input=''.join(json.dumps(x)+'\n' for x in messages),text=True,capture_output=True,timeout=20,check=True)
    out=[json.loads(l) for l in p.stdout.splitlines()]
    if len(out)!=2 or [x['id'] for x in out]!=[1,2]: raise ValueError('invalid RPC response')
    b,r=[x['result'] for x in out]
    if b.get('isError') or r.get('isError'): raise ValueError('REVIEW failed')
    b,r=b['structuredContent'],r['structuredContent']
    if b['status']!='BOOT_OK' or r['status']!='REVIEW_OK' or r['archive_integrity']!='MATCH' or r['write']!='NONE' or r['source_ref']!=ref: raise ValueError('invalid REVIEW receipt')
    return {k:r[k] for k in ('source_ref','source_epistemic_status','archive_integrity','decision','write')}

def native(binary,store,args):
    p=subprocess.run([str(binary),*args],cwd=store,text=True,capture_output=True,timeout=5,check=True)
    return dict(x.split('=',1) for x in p.stdout.strip().split())

def proposal(pending, reviews, call, refs, gain=1, scale=.01):
    if not 0<=gain<=1: raise ValueError('gain')
    # Only the explicitly known diagnostic jobs are supported. No generic commands.
    if any(j['id'] not in refs for j in pending): raise ValueError('unknown job')
    available={j['id']:j for j in pending}; ids=list(refs)
    scores=[int(CLUES.get(reviews[i]['decision'],0)*gain) if i in available else 0 for i in ids]
    # Same supplied forecast interval for both: no invented differentiation from geometry.
    # Explicit fixture units (cost/risk/reversibility), not measured real-world costs.
    vectors=[['40','80','10','5','1'] if i in available else ['-']*5 for i in ids]
    args=['foresight','path','50','10',*vectors[0],*vectors[1],'path',str(scores[0]),str(scores[1]),'100']
    r=call(args)
    if r.get('STATUS')!='HYPOTHESIS' or r.get('WRITE')!='NONE': raise ValueError('invalid native proposal')
    # Map the native two-slot clue potential to a declared model unit, not semantic mass.
    pots=list(map(int,r['POTENTIAL'].split(',')))
    geom=[action(0j,q,(.5,.5,1.),1.,1.,v,scale) for q,v in zip((.2+0j,-.2+0j),pots)]
    route=r['ROUTE'] if r['FORESIGHT']=='PROPOSE_ROUTE' else r['PROBE'] if r['FORESIGHT']=='PROPOSE_EVIDENCE_CHECK' else 'none'
    selection=[]
    if route in SLOTS:
        i=ids[SLOTS.index(route)]
        if i not in available: raise ValueError('native selected unavailable slot')
        selection=[available[i]]
    # A tie is a genuine HOLD; no arbitrary action-minimization from L=T-V.
    return selection, {'scope':'FINITE_SYNTHETIC_GEOMETRY_REAL_LIBRARY_REVIEW','reviews':reviews,'native':r,'rdss_action':dict(zip(ids,geom)), 'slot_map':dict(zip(SLOTS,ids)), 'selection':[x['id'] for x in selection], 'clue_gain':gain,'scale':scale,'geometry_owner':'FIXTURE_NOT_HOTEL_COORDINATES'}

def main():
    p=argparse.ArgumentParser();p.add_argument('--checkpoint',type=pathlib.Path,required=True);p.add_argument('--adapter',type=pathlib.Path,required=True);p.add_argument('--binary',type=pathlib.Path,required=True);p.add_argument('--gain',type=float,default=1);p.add_argument('--jobs',type=pathlib.Path,required=True);p.add_argument('--system',required=True);a=p.parse_args()
    a.adapter=a.adapter.resolve();a.binary=a.binary.resolve()
    job_spec=json.loads(a.jobs.read_text()); jobs=job_spec['jobs']; refs=job_spec['refs']
    if len(jobs)!=2 or len(refs)!=2 or set(refs)!={j['id'] for j in jobs} or any(set(r)!={'shard','event_id'} for r in refs.values()): raise ValueError('two explicitly bound jobs required')
    cfg=json.loads((a.adapter/'host-input.json').read_text());paths=[pathlib.Path(x) for x in cfg['files'].values()];before={str(x):digest(x) for x in paths}
    # Native witness needs a local PNStore. Empty diagnostic medium, never canonical memory.
    with tempfile.TemporaryDirectory() as t:
        store=pathlib.Path(t);subprocess.run([str(a.binary),'init'],cwd=store,check=True,capture_output=True);media=store/'agent-observations.pns';old=digest(media)
        def select(pending,obs):
            reviews={j['id']:review(a.adapter,refs[j['id']]) for j in pending}
            return proposal(pending,reviews,lambda args:native(a.binary,store,args),refs,a.gain)
        def execute(j): return {'exit':0,'scope':'LOCAL_LIBRARY_READ_ONLY','review':review(a.adapter,refs[j['id']])}
        # One accepted source publication per invocation; same existing checkpoint protocol.
        worker=str(uuid.uuid4());deadline=time.monotonic()+5
        while True:
            s,event=run(a.checkpoint,a.system,jobs,execute,clock=source,budget=1,worker_id=worker,selector=select)
            if event!='DUPLICATE':break
            if time.monotonic()>deadline:raise RuntimeError('tick timeout')
            time.sleep(.05)
        assert digest(media)==old
    assert {str(x):digest(x) for x in paths}==before
    print(json.dumps({'event':event,'worker':s['worker'],'epoch':s['epoch'],'clock':s['last'],'queue':s['queue'],'commit_count':len(s['commits']),'proposal':s.get('last_proposal'),'library_unchanged':True,'diagnostic_pnstore_unchanged':True},indent=2))
if __name__=='__main__': main()
