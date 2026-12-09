"""Research candidate: U(1) holonomy -> MEFE ring energy -> bound orbit.

Sources: formalism/rdss-memory-einstein-field-equations-v0.7.md,
formalism/rdss-thought-orbital-memory-v0.6.md, and the exact similarity
map in candidates/attention-focus-orbital-v0.1/test_attention_orbit.py.
Constitutive hypothesis: the selected ring ground-mode and orbital
specific energies share an additive budget B<0 in declared common units.
The ring hop scale is an independent input, not fitted to attention.
No physical or native runtime claim; the event map exchanges angular
momentum with an unspecified reservoir, whose increment is reported.
No arbitrary speed cap, radius floor, or holonomy-to-truth inference.
"""
import math
import numpy as np
import pytest
from algebra.orbital_ternary_memory_algebra import TernaryPath, holonomy
from engines.rdss_memory_mechanics_v32 import orbit_invariants, kepler_period, positive


def ring_energy(phases, hop):
    """MEFE v0.7 ground eigenvalue on one declared oriented closed ring."""
    positive(hop)
    n = len(phases)
    if n < 3 or not all(math.isfinite(p) for p in phases):
        raise ValueError('finite closed ring with at least three edges required')
    w = holonomy(TernaryPath((1,) * n), phases)
    theta = math.atan2(w.imag, w.real)
    return 4 * hop * math.sin(theta / (2*n))**2


def exchange(z, v, mu, before, after, hop):
    """Reversible fixed-eccentricity event; not a continuous force law."""
    if len(before) != len(after):
        raise ValueError('same ring required')
    h0, h1 = ring_energy(before, hop), ring_energy(after, hop)
    e0, j0 = orbit_invariants(z, v, mu)
    budget = e0 + h0
    if not math.isfinite(budget) or budget >= 0 or j0 == 0:
        raise ValueError('negative combined budget and nonradial orbit required')
    e1 = budget - h1
    s = e0 / e1
    zz, vv = s*z, v/math.sqrt(s)
    _, j1 = orbit_invariants(zz, vv, mu)
    return zz, vv, j0-j1


def test_ring_spectral_and_gauge():
    rng = np.random.default_rng(42)
    for n in (3, 6, 12, 36):
        for _ in range(20):
            p = rng.uniform(-math.pi, math.pi, n)
            g = rng.uniform(-math.pi, math.pi, n)
            u = np.zeros((n,n), complex)
            u[np.arange(n), (np.arange(n)+1)%n] = np.exp(1j*p)
            oracle = np.linalg.eigvalsh(2*np.eye(n)-u-u.conj().T)[0]
            assert ring_energy(p, 1) == pytest.approx(oracle, abs=2e-14)
            assert ring_energy(p+g-np.roll(g,-1), 1) == pytest.approx(oracle, abs=2e-14)
            assert ring_energy(-p, 1) == pytest.approx(oracle, abs=2e-14)


@pytest.mark.parametrize('v', [1j, .2+.8j, -.3-.9j, 1.2j])
def test_exchange_and_release(v):
    z, mu, hop = 1+0j, 1., .25
    p, q = [0.]*6, [2.4]+[0.]*5
    e, j = orbit_invariants(z, v, mu)
    zz, vv, dj = exchange(z, v, mu, p, q, hop)
    ee, jj = orbit_invariants(zz, vv, mu)
    assert ee < e < 0 and abs(zz) < abs(z) and abs(vv) > abs(v)
    assert ee+ring_energy(q, hop) == pytest.approx(e)
    assert jj+dj == pytest.approx(j)
    assert 1+2*ee*jj**2/mu**2 == pytest.approx(1+2*e*j**2/mu**2, abs=1e-12)
    assert kepler_period(-mu/(2*ee), mu) < kepler_period(-mu/(2*e), mu)
    z2,v2,dj2 = exchange(zz,vv,mu,q,p,hop)
    assert (z2,v2) == pytest.approx((z,v))
    assert dj+dj2 == pytest.approx(0, abs=1e-12)


def test_no_winding_pump_and_stress():
    z,v,mu,hop = 1+0j,1j,1.,1.
    p = [0.]*6
    for i in range(1,10001):
        q = [i*.017]+[0.]*5
        z,v,_ = exchange(z,v,mu,p,q,hop)
        e,j = orbit_invariants(z,v,mu)
        assert e < 0 and j > 0
        assert e+ring_energy(q,hop) == pytest.approx(-.5,abs=1e-10)
        assert abs(z) >= .5/(.5+4*hop*math.sin(math.pi/12)**2)-1e-10
        p=q
    z,v,_ = exchange(z,v,mu,p,[0.]*6,hop)
    assert (z,v) == pytest.approx((1+0j,1j),abs=1e-10)


def test_controls():
    p=[0.]*6
    assert exchange(1+0j,1j,1.,p,p,1.) == pytest.approx((1+0j,1j,0.))
    assert exchange(1+0j,1j,1.,p,[math.tau]+[0.]*5,1.) == pytest.approx((1+0j,1j,0.))
    with pytest.raises(ValueError):
        exchange(1+0j,1j,1.,[math.pi]+[0.]*5,p,10.)
    with pytest.raises(ValueError):
        exchange(1+0j,2j,1.,p,p,1.)
    with pytest.raises(ValueError):
        exchange(1+0j,1j,1.,p,[0.]*3,1.)
