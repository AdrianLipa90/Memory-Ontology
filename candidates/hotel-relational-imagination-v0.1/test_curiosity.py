"""Offline diagnostic of the TIR two-path discrepancy. Not a PNCS/PNV runtime.
No private data, external effects, or live AUX. The query oracle is synthetic.
"""
import numpy as np
import json
from pathlib import Path

PAULI=np.array([[[0,1],[1,0]],[[0,-1j],[1j,0]],[[1,0],[0,-1]]],complex)
def E(v): return np.einsum('i,ijk->jk',v,PAULI)
def norm(a): return float(np.sqrt(max(0,np.trace(a.conj().T@a).real/2)))
def transport(w,e): return w@e@w.conj().T
def predicted(a,b,w): return a+transport(w,b)
def U(rng):
    v=rng.normal(size=4); v/=np.linalg.norm(v)
    return v[0]*np.eye(2)+1j*E(v[1:])

def fixture(seed):
    rng=np.random.default_rng(seed); affected=set(rng.choice(48,12,replace=False).tolist()); data=[]
    for i in range(56):
        # Four room positions in a common frame; two independent path observations.
        x,y,w,z=rng.normal(size=(4,3))
        es=[y-x,z-y,w-x,z-w]
        es=[v+rng.normal(0,.04,3) for v in es]
        if i in affected:
            v=rng.normal(size=3); es[1]+=v/np.linalg.norm(v)*rng.uniform(.04,.35)
        if i>=48: es[3]+=rng.normal(size=3)*2 # deliberately different context; not composable together
        a,b,c,d=map(E,es); p=predicted(a,b,np.eye(2)); q=predicted(c,d,np.eye(2)); direct=E(z-x)
        data.append(dict(id=i,p=p,q=q,direct=direct,compatible=i<48,affected=i in affected,score=norm(p-q)))
    return data

def run():
    rows=[]; max_cov=0.
    for seed in range(128):
        data=fixture(seed); valid=[r for r in data if r['compatible']]; ranking=sorted(valid,key=lambda r:(-r['score'],r['id']))
        rng=np.random.default_rng(seed+5000)
        selected=ranking[:12]; random=[valid[i] for i in rng.choice(len(valid),12,replace=False)]
        # Matched observation budget, identical initial graph; only question choice differs.
        def metrics(rs):
            return dict(affected=sum(r['affected'] for r in rs), direct_error_sum=sum(max(norm(r['direct']-r['p']),norm(r['direct']-r['q'])) for r in rs))
        # After a synthetic verified answer, the question is no longer unknown.
        known=set(); remembered=[]; forgotten=[]
        for _ in range(12):
            r=next(r for r in ranking if r['id'] not in known); remembered.append(r['id']); known.add(r['id']); forgotten.append(ranking[0]['id'])
        assert len(set(remembered))==12 and len(set(forgotten))==1
        assert all(r['compatible'] for r in selected)
        # Covariance with independent intermediate frames, checked on separate two-edge paths.
        a,b=E(rng.normal(size=3)),E(rng.normal(size=3)); W=U(rng); gx,gy=U(rng),U(rng); ref=E(rng.normal(size=3))
        D=ref-predicted(a,b,W); D2=transport(gx,ref)-predicted(transport(gx,a),transport(gy,b),gx@W@gy.conj().T)
        max_cov=max(max_cov,norm(D2-transport(gx,D)))
        rows.append(dict(seed=seed,geometry=metrics(selected),random=metrics(random),unique_with_memory=len(set(remembered)),unique_without_memory=len(set(forgotten))))
    def avg(key,field): return float(np.mean([r[key][field] for r in rows]))
    # A shared systematic bias is invisible to path disagreement.
    true=E([0,0,0]); p=q=E([.3,0,0]); blind=dict(disagreement=norm(p-q),direct_error=norm(p-true))
    out=dict(scope='synthetic finite two-path TIR diagnostic, not native execution',seeds=128,candidates_per_seed=48,context_mismatch_excluded_per_seed=8,affected_per_seed=12,budget=12,
      averages={k:{f:avg(k,f) for f in ('affected','direct_error_sum')} for k in ('geometry','random')},
      random_expected_affected=3, geometry_wins=sum(r['geometry']['affected']>r['random']['affected'] for r in rows),geometry_ties=sum(r['geometry']['affected']==r['random']['affected'] for r in rows),
      unique_questions_with_memory=12,unique_questions_without_memory=1,max_covariance_error=max_cov,shared_bias_control=blind, rows=rows)
    assert max_cov<1e-12 and blind['disagreement']==0 and blind['direct_error']>.2
    Path(__file__).with_name('receipt.json').write_text(json.dumps(out,indent=2))
    print(json.dumps({k:v for k,v in out.items() if k!='rows'},indent=2))
if __name__=='__main__':run()