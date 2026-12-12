import pathlib, tempfile, subprocess, unittest, json, os, shutil, hashlib
from consolidate import review, proposal, native, digest
from rdss_sector import action
from continuity import run,load
BINARY=pathlib.Path(os.environ['NOEMA_AGENT_MEMORY']).resolve()
JOBS=[{'id':i,'kind':'library_review','priority':0,'bundle':'review'} for i in ('a','b')]
REFS={i:{'shard':'fixture-shard','event_id':i} for i in ('a','b')}
class Integration(unittest.TestCase):
 @classmethod
 def setUpClass(cls):
    cls.tmp=tempfile.TemporaryDirectory(); cls.store=pathlib.Path(cls.tmp.name); cls.adapter=cls.store/'adapter'; cls.adapter.mkdir()
    for n in ('mcp-library-port.mjs','library-sequence.mjs'): shutil.copy(pathlib.Path(__file__).parent/'review'/n,cls.adapter/n)
    def write(name,obj):
        p=cls.adapter/(name+'.json'); p.write_text(json.dumps(obj)); return {'file_id':name,'sha256':digest(p),'bytes':p.stat().st_size}
    shard=write('fixture-shard',{'events':[{'event_id':'a','epistemic_status':'EXECUTION_CLAIM_CORRECTION'},{'event_id':'b','epistemic_status':'HISTORICALLY_REPORTED_RESULT'}]})
    idx=write('fixture-index',{'schema':'PNAML_LIBRARY_BOOT_INDEX_V01','storage':'CHATGPT_LIBRARY','shards':[dict(shard,events=2)]})
    prj=write('fixture-projection',{'schema':'PNAML_LIBRARY_OCCURRENCE_PROJECTION_V01','source_index_sha256':idx['sha256'],'authority':'LIBRARY_SOURCE_SHARDS','occurrences':list(REFS.values()),'edges':[]})
    cfg={'files':{n:str(cls.adapter/(n+'.json')) for n in ('fixture-shard','fixture-index','fixture-projection')},'index':idx,'projection':prj}
    (cls.adapter/'host-input.json').write_text(json.dumps(cfg)); cls.sources={pathlib.Path(p):digest(pathlib.Path(p)) for p in cfg['files'].values()}
    subprocess.run([str(BINARY),'init'],cwd=cls.store,check=True,capture_output=True)
    cls.media=cls.store/'agent-observations.pns';cls.before=digest(cls.media)
    cls.reviews={j['id']:review(cls.adapter,REFS[j['id']]) for j in JOBS}
 @classmethod
 def tearDownClass(cls):
    assert digest(cls.media)==cls.before
    assert {p:digest(p) for p in cls.sources}==cls.sources
    cls.tmp.cleanup()
 def call(self,args):return native(BINARY,self.store,args)
 def plan(self,gain=1,jobs=JOBS,reviews=None):return proposal(jobs,self.reviews if reviews is None else reviews,self.call,REFS,gain)
 def test_review(self):
    self.assertEqual([self.reviews[j['id']]['decision'] for j in JOBS],['REQUIRE_EXECUTION_RECEIPT','PROPOSE_EVIDENCE_CHECK'])
 def test_clue_changes_priority(self):
    s,p=self.plan();self.assertEqual([j['id'] for j in s],['a']);self.assertEqual(p['native']['POTENTIAL'],'-20,-10')
 def test_ablation(self):
    s,p=self.plan(0);self.assertEqual(s,[]);self.assertEqual(p['native']['PROBE'],'none');a,b=p['rdss_action'].values();self.assertAlmostEqual(a['action'],b['action'])
 def test_action_perturbation(self):
    _,p=self.plan();a,b=p['rdss_action'].values();self.assertAlmostEqual(a['base_action'],b['base_action']);self.assertAlmostEqual(a['action']-b['action'],.1)
 def test_reversed_clue(self):
    a,b=[j['id'] for j in JOBS];s,p=self.plan(reviews={a:self.reviews[b],b:self.reviews[a]});self.assertEqual(s[0]['id'],b)
 def test_restart_remaining(self):
    s,p=self.plan(jobs=JOBS[1:]);self.assertEqual(s[0]['id'],JOBS[1]['id']);self.assertEqual(p['native']['A'],'UNKNOWN')
 def test_hold_durable(self):
    p=self.store/'hold.json';o={'owner':'fixture','seq':1,'tick':1,'phase_2pi':None,'phase_4pi':None,'heartbeat_ns':1}
    s,e=run(p,'fixture',JOBS,lambda j:self.fail('must not dispatch'),lambda:o,selector=lambda pending,obs:self.plan(0,pending));self.assertEqual(s['commits'],[]);self.assertEqual([j['state'] for j in load(p)['queue']],['PENDING','PENDING'])
 def test_geometry_refinement(self):
    a=action(0j,.2+0j,(.5,.5,1),1,1,0,.01);m=(1-(1-.2**2)**.5)/.2
    b=action(0j,m+0j,(.5,.5,.5),1,1,0,.01);c=action(m+0j,.2+0j,(.5,.5,.5),1,1,0,.01);self.assertAlmostEqual(a['action'],b['action']+c['action'])
if __name__=='__main__':unittest.main(verbosity=2)
