import itertools
import importlib.util
import sys
from pathlib import Path
import unittest

path = Path(__file__).resolve().parents[1] / 'engines/reconstruction/orbital_reconstruction.py'
spec = importlib.util.spec_from_file_location('candidate_reconstruction', path)
m = importlib.util.module_from_spec(spec)
sys.modules[spec.name] = m
spec.loader.exec_module(m)


def p(i, weight=1., invariant='I', provenance='a', status='OBSERVED'):
    return dict(projection_id=i, weight=weight, invariant=invariant,
                provenance_commitment=provenance, status=status)


class CandidateRegression(unittest.TestCase):
    def test_replay_and_lifecycle(self):
        a = p('a')
        self.assertEqual(m.reconstruct([a]*1000)['status'], 'INSUFFICIENT_EVIDENCE')
        self.assertEqual(m.reconstruct([a, dict(a,status='COMMITTED')])['support'], 1)
        r = m.reconstruct([a, a, p('b')])
        self.assertEqual((r['support'], r['replayed_projections']), (2,1))
        self.assertEqual(r['independent_evidence_status'], 'NOT_ESTABLISHED')

    def test_collision(self):
        for b in (p('a',2), p('a',invariant='J'), p('a',provenance='b')):
            for seq in itertools.permutations([p('a'), b, p('c')]):
                self.assertEqual(m.reconstruct(seq)['reason'], 'PROJECTION_ID_COLLISION')

    def test_all_conflicts(self):
        seq = [p('a',invariant='A'),p('b',invariant='B'),p('c',invariant='C')]
        for perm in itertools.permutations(seq):
            self.assertEqual(m.reconstruct(perm,min_support=1)['candidate_invariants'], ['A','B','C'])

    def test_order_independent_weights(self):
        seq = [p('a',1e16),p('b',1),p('c',1)]
        for perm in itertools.permutations(seq):
            self.assertEqual(m.reconstruct(perm)['weight'], 10000000000000002.)

    def test_overflow(self):
        with self.assertRaisesRegex(ValueError,'overflow'):
            m.reconstruct([p('a',1e308),p('b',1e308)])

    def test_hypothetical(self):
        self.assertEqual(m.reconstruct([p('a'),p('b',status='IMAGINED')])['support'],1)
        with self.assertRaises(ValueError):
            m.authorize_output('RECALLED',provenance_verified=False)

if __name__ == '__main__':
    unittest.main()
