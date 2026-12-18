"""Offline HRO contract checks. Run: python -m unittest discover -s tests -p 'test_hilbert_reception_operator.py'."""
import math
import random
import unittest
from engines.hilbert_reception_operator import split_state, reconstruct, phase


class TestHRO(unittest.TestCase):
    def test_primitive(self):
        self.assertEqual(split_state((1j,)), (1.0, (1j,)))
        self.assertEqual(phase(-1j), -1j)

    def test_scalar_roundtrip(self):
        for z in (3+4j, -2-7j, 1e-300+2e-300j, 1e300-2e300j):
            r, u = split_state((z,))
            self.assertLessEqual(abs(reconstruct(r, u)[0] / z - 1), 1e-14)

    def test_idempotence(self):
        self.assertAlmostEqual(abs(phase(phase(3+4j)) - phase(3+4j)), 0)

    def test_multiplicative_phase(self):
        a, b = 2+3j, -4+5j
        self.assertAlmostEqual(abs(phase(a*b) - phase(a)*phase(b)), 0)

    def test_same_phase_different_scale(self):
        r1, u1 = split_state((2j,))
        r2, u2 = split_state((5j,))
        self.assertEqual(u1, u2)
        self.assertNotEqual(r1, r2)
        self.assertNotEqual(reconstruct(r1, u1), reconstruct(r2, u2))

    def test_vector36(self):
        rng = random.Random(36)
        for _ in range(100):
            z = tuple(complex(rng.uniform(-1,1), rng.uniform(-1,1)) for _ in range(36))
            r, u = split_state(z)
            self.assertAlmostEqual(sum(abs(v)**2 for v in u), 1)
            self.assertLess(max(abs(a-b) for a,b in zip(z,reconstruct(r,u))), 1e-14)

    def test_fs_global_phase(self):
        z = (1+2j, 3-1j, 0j)
        _, u = split_state(z)
        _, v = split_state(tuple(7j*x for x in z))
        self.assertAlmostEqual(abs(sum(a.conjugate()*b for a,b in zip(u,v))), 1)
        self.assertNotEqual(u, v)  # global phase retained before projective quotient

    def test_relative_amplitude(self):
        _, u = split_state((1, 3j, 0))
        self.assertAlmostEqual(abs(u[1]/u[0]), 3)
        self.assertEqual(u[2], 0)

    def test_invalid_input(self):
        for x in ((), (0,), (0,0), (math.inf,), (math.nan,)):
            with self.assertRaises(ValueError):
                split_state(x)

    def test_invalid_reconstruction(self):
        for r, u in ((0,(1,)),(-1,(1,)),(1,(2,)),(1,()),(1,(math.nan,))):
            with self.assertRaises(ValueError):
                reconstruct(r,u)

    def test_phase_transport(self):
        links = (phase(1+1j), phase(2-3j), phase(-1+2j))
        loop = math.prod(links)
        reverse = math.prod(v.conjugate() for v in reversed(links))
        self.assertAlmostEqual(abs(loop*reverse-1), 0)


if __name__ == "__main__":
    unittest.main()
