"""Offline regression witness for EBRE v1.1 + candidate reconstruction.
No new runtime. Scope/origin bindings are declared synthetic test metadata.
"""
import argparse
import importlib.util
import itertools
import json
import sys
from pathlib import Path

KEYS = ('primary', 's', 'sq', 'qv', 'r', 'rv', 'vw')


def run(engine):
    spec = importlib.util.spec_from_file_location('candidate_reconstruction', engine)
    m = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = m
    spec.loader.exec_module(m)

    def projection(key, j, scope='A', origin=None, status='OBSERVED'):
        return dict(projection_id=f'{scope}:{key}:{j}', invariant=key,
                    provenance_commitment=origin or f'{scope}:{key}:{j}',
                    weight=1., status=status, scope=scope)

    def active_flags(history, scope='A'):
        # This is a materialized view, not deletion of historical projections.
        revoked = {e['origin'] for e in history if e['kind'] == 'correction'
                   and e['scope'] == scope}
        projections = [e['projection'] for e in history if e['kind'] == 'observation'
                       and e['projection']['scope'] == scope
                       and e['projection']['provenance_commitment'] not in revoked]
        return {k: m.reconstruct([p for p in projections if p['invariant'] == k])
                ['status'] == 'RECONSTRUCTED' for k in KEYS}

    def ebre(a):
        # Source equations EBRE v1.1, independent Python readout; not PNV execution.
        q = a['primary'] or (a['s'] and a['sq'])
        v = (q and a['qv']) or (a['r'] and a['rv'])
        return q, v, v and a['vw']

    def oracle(a):
        # Entailment by all satisfying valuations of the Horn fragment.
        models = [(q,v,w) for q,v,w in itertools.product((False,True),repeat=3)
                  if (not (a['primary'] or (a['s'] and a['sq'])) or q)
                  and (not (q and a['qv']) or v)
                  and (not (a['r'] and a['rv']) or v)
                  and (not (v and a['vw']) or w)]
        assert models
        return tuple(all(x[i] for x in models) for i in range(3))

    def obs(p): return dict(kind='observation', projection=p)
    def correction(origin, scope='A'):
        return dict(kind='correction', origin=origin, scope=scope)

    counts = dict(states=0, revisions=0, preserved_supported_conclusions=0,
                  withdrawn_conclusions=0, unchanged_under_recheck=0)
    for bits in itertools.product((False,True),repeat=7):
        flags = dict(zip(KEYS,bits))
        history = tuple(obs(projection(k,j)) for k in KEYS
                        for j in range(2 if flags[k] else 1))
        before = active_flags(history)
        assert before == flags and ebre(before) == oracle(before)
        counts['states'] += 1
        for k in KEYS:
            event = correction(f'A:{k}:0')
            updated = history + (event,)
            after = active_flags(updated)
            expected = {**flags,k:False}
            assert after == expected and ebre(after) == oracle(expected)
            assert updated[:-1] == history and active_flags(history) == before
            assert active_flags(updated+(event,)) == after
            a,b = ebre(before),ebre(after)
            counts['revisions'] += 1
            counts['preserved_supported_conclusions'] += sum(x and y for x,y in zip(a,b))
            counts['withdrawn_conclusions'] += sum(x and not y for x,y in zip(a,b))
            counts['unchanged_under_recheck'] += int(a==b)
    # Shared source can affect multiple routes. Distinct scope is unaffected.
    history = tuple(obs(projection(k,j,scope,'shared' if j==0 else None))
                    for scope in ('A','B') for k in KEYS for j in range(2))
    new = history + (correction('shared'),)
    assert ebre(active_flags(history)) == (True,True,True)
    assert ebre(active_flags(new)) == (False,False,False)
    assert ebre(active_flags(new,'B')) == (True,True,True)
    # Two contexts, replay or imagined support cannot fill a missing projection.
    a=obs(projection('primary',0)); b=obs(projection('primary',1,'B'))
    imagined=obs(projection('primary',1,status='IMAGINED'))
    assert not active_flags((a,b))['primary']
    assert not active_flags((a,)*1000)['primary']
    assert not active_flags((a,imagined))['primary']
    # Different IDs from the same source are valid reconstruction support,
    # but revocation of that source invalidates both. No independence claim.
    copies=tuple(obs(projection('primary',j,origin='one')) for j in range(2))
    assert active_flags(copies)['primary']
    assert not active_flags(copies+(correction('one'),))['primary']
    return dict(scope='offline reconstruction-to-EBRE support fixture; not PNV runtime',
                counts=counts, controls={'shared_origin_cascade':True,'scope_isolation':True,
                'cross_scope_exclusion':True,'replay_exclusion':True,'imagined_exclusion':True,
                'same_origin_revocation':True,'historical_prefix_preserved':True,
                'duplicate_correction_view_idempotent':True},
                limitations=['metadata and mapping to support flags explicitly supplied',
                             'reconstructed support is not independent evidence',
                             'append-only tuple fixture, not durable PNAML replay',
                             'finite monotone graph only; no restoration or cyclic dependency semantics'])


if __name__ == '__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('--engine',type=Path,default=Path(__file__).resolve().parents[2]/'engines/reconstruction/orbital_reconstruction.py')
    parser.add_argument('--out',type=Path,default=Path(__file__).with_name('correction_bridge_receipt.json'))
    args=parser.parse_args()
    result=run(args.engine)
    args.out.write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps(result,indent=2))
