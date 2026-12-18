"""HRO Euler–Bombelli phase lift; exact rational turns, approximate complex readout."""
from fractions import Fraction
import cmath
import math


def euler_turns(inverse_radius=1):
    """e^(i*pi*a), a=1/r>0, in full turns; a is dimensionless."""
    a = Fraction(inverse_radius)
    if a <= 0:
        raise ValueError("positive inverse radius required")
    return a / 2


def root_lift(turns, branch=0):
    """One of two square-root lifts; branch 0 follows the unwrapped path."""
    if type(branch) is not int or branch not in (0, 1):
        raise ValueError("branch must be 0 or 1")
    return (Fraction(turns) + branch) / 2


def root_pair(turns):
    return root_lift(turns, 0), root_lift(turns, 1)


def recover_parent(lift, branch):
    """Exact parent lift, provided the branch tag has been retained."""
    if type(branch) is not int or branch not in (0, 1):
        raise ValueError("branch must be 0 or 1")
    return 2 * Fraction(lift) - branch


def read_phase(turns):
    """Numerical U(1) projection; never use it to recover the winding."""
    q = Fraction(turns) % 1
    cardinal = {Fraction(0): 1+0j, Fraction(1, 4): 1j,
                Fraction(1, 2): -1+0j, Fraction(3, 4): -1j}
    if q in cardinal:
        return cardinal[q]
    return cmath.exp(2j * math.pi * float(q))
