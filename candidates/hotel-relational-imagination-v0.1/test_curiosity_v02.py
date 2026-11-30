"""Synthetic TIR audit: matched budgets, no label access until query.
No native execution. A shared lineage is a risk signal, not proof of error.
"""
import json
from pathlib import Path
import numpy as np

N, BUDGET, SEEDS = 60, 12, 256


def fixture(seed, informative):
    rng = np.random.default_rng(seed)
    truth = rng.normal(size=(N, 3))
    p = truth + rng.normal(0, .04, (N, 3))
    q = truth + rng.normal(0, .04, (N, 3))
    kinds = np.zeros(N, dtype=int)
    ids = rng.permutation(N)
    kinds[ids[:10]] = 1  # differential error
    kinds[ids[10:20]] = 2  # shared error
    for i in ids[:20]:
        v = rng.normal(size=3)
        v *= rng.uniform(.15, .40) / np.linalg.norm(v)
        p[i] += v
        if kinds[i] == 2:
            q[i] += v
    # Observable source-lineage metadata. The association is an explicit
    # fixture assumption; the null experiment removes it.
    probability = np.where(kinds == 2, .8, .25) if informative else np.full(N, .35)
    shared = rng.random(N) < probability
    return p, q, shared, kinds, truth


def choose(p, q, shared, seed):
    rng = np.random.default_rng(seed + 90000)
    d = np.linalg.norm(p - q, axis=1)
    order = np.argsort(-d, kind='stable')
    lineage = np.lexsort((rng.random(N), -shared.astype(int)))
    def mixture(a, b, n):
        first = list(a[:n])
        return np.array(first + [i for i in b if i not in first][:BUDGET-n])
    return {
        'random': rng.permutation(N)[:BUDGET],
        'discrepancy': order[:BUDGET],
        'lineage': lineage[:BUDGET],
        'discrepancy_plus_random': mixture(order, rng.permutation(N), 8),
        'discrepancy_plus_lineage': mixture(order, lineage, 8),
    }


def run():
    result = {}
    for informative in (True, False):
        rows = {}
        for seed in range(SEEDS):
            p, q, shared, kinds, truth = fixture(seed, informative)
            selection = choose(p, q, shared, seed)
            for policy, idx in selection.items():
                assert len(idx) == len(set(idx)) == BUDGET
                # Direct oracle only after selection; all policies receive
                # identical measurement budget and exact synthetic truth.
                actual = np.maximum(np.linalg.norm(p[idx]-truth[idx], axis=1),
                                    np.linalg.norm(q[idx]-truth[idx], axis=1))
                rows.setdefault(policy, []).append([sum(kinds[idx]==1),
                    sum(kinds[idx]==2), sum(kinds[idx]!=0), sum(actual > .12)])
        result['informative' if informative else 'null'] = {
            k: dict(zip(('differential','shared','injected_total','error_over_0.12'),
                        np.mean(v, axis=0).tolist())) for k,v in rows.items()}
    # A same-prediction pair is indistinguishable under discrepancy alone.
    assert np.linalg.norm(np.array([.3,0,0])-np.array([.3,0,0])) == 0
    out = {'scope':'synthetic offline audit, not native PNCS/PNV',
           'seeds_per_regime':SEEDS,'candidates':N,'budget':BUDGET,
           'differential':10,'shared':10,'results':result}
    Path(__file__).with_name('curiosity_v02_receipt.json').write_text(json.dumps(out,indent=2)+'\n')
    print(json.dumps(out,indent=2))

if __name__ == '__main__':
    run()
