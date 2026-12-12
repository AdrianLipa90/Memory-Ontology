import os, pathlib, tempfile, unittest
from continuity import *

def obs(owner='p1',seq=1,tick=None):
    return {'owner':owner,'seq':seq,'tick':seq if tick is None else tick,'phase_2pi':None,'phase_4pi':None,'heartbeat_ns':1}
def job(i,priority=1,bundle='a'): return {'id':i,'kind':'library_review','priority':priority,'bundle':bundle}
def ok(j): return {'exit':0,'scope':'SYNTHETIC_TEST'}
class Test(unittest.TestCase):
    def setUp(self): self.tmp=tempfile.TemporaryDirectory(); self.p=pathlib.Path(self.tmp.name)/'state.json'
    def tearDown(self): self.tmp.cleanup()
    def run_at(self,o,jobs=(),budget=1): return run(self.p,'test',jobs,ok,lambda:o,budget)
    def test_restart_and_queue(self):
        a,_=self.run_at(obs(),[job('x'),job('y')]); b,_=self.run_at(obs(seq=2)); self.assertEqual(b['worker']['previous'],a['worker']['id']); self.assertEqual([j['state'] for j in b['queue']],['DONE','DONE']); self.assertEqual(len(b['commits']),2)
    def test_duplicate(self):
        self.run_at(obs(),[job('a'),job('b')]); b,e=self.run_at(obs()); self.assertEqual(e,'DUPLICATE'); self.assertEqual(len(b['commits']),1)
    def test_producer_restart(self):
        self.run_at(obs(seq=20)); b,e=self.run_at(obs('p2',0)); self.assertEqual(e,'SOURCE_RESTART_OR_RESET'); self.assertEqual(b['epoch'],2); self.assertEqual(b['interruptions'][-1]['cause'],'UNKNOWN')
    def test_reset_same_owner(self):
        self.run_at(obs(seq=20)); b,e=self.run_at(obs(seq=0)); self.assertEqual(b['epoch'],2)
    def test_gap_not_outage(self):
        self.run_at(obs()); b,_=self.run_at(obs(seq=9)); self.assertEqual(b['interruptions'][-1]['unobserved_sequences'],7); self.assertIn('NOT_PROVEN_OUTAGE',b['interruptions'][-1]['cause'])
    def test_bundle_budget(self):
        b,_=self.run_at(obs(),[job('a',1,'other'),job('b',4),job('c',3)],2); self.assertEqual([j['job'] for j in b['commits']],['b','c']); self.assertEqual(b['queue'][0]['state'],'PENDING')
    def test_duplicate_id(self):
        self.run_at(obs(),[job('x')]); b,_=self.run_at(obs(seq=2),[job('x')]); self.assertEqual(len(b['commits']),1)
        with self.assertRaises(ValueError): self.run_at(obs(seq=3),[job('x',2)])
    def test_crash_recovery(self):
        pid=os.fork()
        if pid==0: run(self.p,'test',[job('x')],ok,lambda:obs(),crash=True); os._exit(99)
        _,st=os.waitpid(pid,0); self.assertEqual(os.waitstatus_to_exitcode(st),77)
        a=load(self.p); self.assertEqual(a['queue'][0]['state'],'RUNNING'); self.assertEqual(len(a['commits']),0)
        b,_=self.run_at(obs(seq=2)); self.assertEqual(b['queue'][0]['attempts'],2); self.assertEqual(len(b['commits']),1); self.assertEqual(b['queue'][0]['state'],'DONE')
    def test_unknown_phase(self):
        b,_=self.run_at(obs()); self.assertIsNone(b['last']['phase_4pi'])
    def test_same_worker_multiple_ticks(self):
        a,_=run(self.p,"test",[job("a"),job("b")],ok,lambda:obs(),worker_id="worker-a")
        b,_=run(self.p,"test",[],ok,lambda:obs(seq=2),worker_id="worker-a")
        self.assertEqual(b["worker_runs"],1); self.assertEqual(b["worker"],a["worker"]); self.assertEqual(len(b["commits"]),2)
    def test_wrong_identity(self):
        self.run_at(obs()); self.assertRaises(ValueError,run,self.p,'other',[],ok,lambda:obs(seq=2))
if __name__=='__main__': unittest.main(verbosity=2)
