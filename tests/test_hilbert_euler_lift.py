from fractions import Fraction as F
import math
import random
import unittest
from engines.hilbert_euler_lift import (
    euler_turns, root_lift, root_pair, recover_parent, read_phase,
)


class TestEulerLift(unittest.TestCase):
    def test_primitive(self):
        self.assertEqual(euler_turns(), F(1, 2))
        self.assertEqual(tuple(map(read_phase, root_pair(euler_turns()))), (1j, -1j))

    def test_literal_no_i(self):
        self.assertAlmostEqual(math.sqrt(math.exp(math.pi)), math.exp(math.pi/2))
        self.assertNotEqual(math.exp(math.pi/2), 1)

    def test_norm_and_square(self):
        for q in (F(-9, 7), F(0), F(2, 3), F(1001, 13)):
            for lift in root_pair(q):
                u = read_phase(lift)
                self.assertAlmostEqual(abs(u), 1)
                self.assertLess(abs(u*u-read_phase(q)), 2e-15)

    def test_antipodes(self):
        for q in (F(1, 7), F(-3, 8), F(9, 2)):
            a, b = map(read_phase, root_pair(q))
            self.assertLess(abs(a+b), 2e-15)

    def test_half_full_time(self):
        for q in (F(0), F(2, 7), F(-5, 9)):
            u = read_phase(root_lift(q))
            self.assertLess(abs(read_phase(root_lift(q+1))+u), 2e-15)
            self.assertEqual(read_phase(root_lift(q+2)), u)
            self.assertNotEqual(root_lift(q+2), root_lift(q))

    def test_reconstruct(self):
        rng = random.Random(36)
        for _ in range(1000):
            q = F(rng.randint(-10**30, 10**30), rng.randint(1, 1000))
            for b in (0, 1):
                self.assertEqual(recover_parent(root_lift(q,b), b), q)

    def test_branch_required(self):
        a = root_lift(F(2, 7), 1)
        self.assertNotEqual(recover_parent(a, 0), F(2, 7))

    def test_invalid(self):
        for a in (0, -1):
            with self.assertRaises(ValueError):
                euler_turns(a)
        for b in (-1, 2, True, 0.5):
            with self.assertRaises(ValueError):
                root_lift(0, b)

    def test_large_winding(self):
        q = F(10**50+1) + F(1, 3)
        self.assertEqual(read_phase(q), read_phase(F(1, 3)))
        self.assertEqual(read_phase(root_lift(q)), read_phase(F(2, 3)))
        self.assertEqual(recover_parent(root_lift(q), 0), q)

    def test_variable_radius_no_go(self):
        a = F(2)
        self.assertEqual(abs(read_phase(root_lift(euler_turns(a)))), 1)
        self.assertNotEqual(abs(read_phase(root_lift(euler_turns(a)))), a)

    def test_loop(self):
        edges = [F(1, 7), F(-2, 11), F(3, 5)]
        u = math.prod(read_phase(root_lift(q)) for q in edges)
        self.assertLess(abs(u-read_phase(root_lift(sum(edges)))), 2e-15)
        self.assertLess(abs(u*math.prod(read_phase(root_lift(-q)) for q in reversed(edges))-1), 2e-15)


if __name__ == "__main__":
    unittest.main()
