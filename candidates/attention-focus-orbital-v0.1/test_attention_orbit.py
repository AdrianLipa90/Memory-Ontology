"""Attention/focus orbital candidate, 2026-12-08; finite numerical witness.

Reuse source Kepler invariants and propagation. For a bound nonradial
orbit, the similarity map (z,v)->(s*z,v/sqrt(s)) preserves eccentricity,
scales specific energy by 1/s and angular momentum by sqrt(s).
Log-axis relaxation toward an independently supplied positive reference
axis is an exact flow for constant nonnegative drive. No speed clipping.
Drive is a declared fixture, NOT a derived holonomy or salience operator;
reference axis is a model input, NOT zeta0 or an inferred physical radius.
This is an open-system event map: external work and torque are required.
It is not a native PNLF band update, autonomous focus, or physical proof.
"""
from math import expm1, isfinite, log, sqrt

import pytest
from engines.rdss_memory_mechanics_v32 import (
    kepler_period, kepler_segment, orbit_invariants, positive, nonnegative,
)


def elements(z, v, mu):
    energy, momentum = orbit_invariants(z, v, mu)
    if not isfinite(energy) or not isfinite(momentum) or energy >= 0 or momentum == 0:
        raise ValueError("bound nonradial orbit required")
    axis = -mu / (2 * energy)
    return axis, energy, momentum


def focus_event(z, v, mu, reference_axis, drive, dt):
    """Exact log-axis relaxation over an explicitly declared event interval."""
    axis, _, _ = elements(z, v, mu)
    positive(reference_axis)
    nonnegative(drive)
    nonnegative(dt)
    fraction = -expm1(-drive * dt)
    scale = (reference_axis / axis) ** fraction
    return scale * z, v / sqrt(scale)


@pytest.mark.parametrize("v", [1j, .2+.8j, -.3-.9j, 1.2j])
@pytest.mark.parametrize("drive", [0., .1, 1., 100.])
def test_bound_similarity(v, drive):
    z, mu = 1+0j, 1.
    a, e, j = elements(z, v, mu)
    target = a / 2
    zz, vv = focus_event(z, v, mu, target, drive, 1.)
    aa, ee, jj = elements(zz, vv, mu)
    s = aa / a
    assert target - 1e-12 <= aa <= a + 1e-12
    assert ee < 0 and jj * j > 0
    assert ee == pytest.approx(e / s)
    assert jj == pytest.approx(j * sqrt(s))
    assert 1+2*ee*jj**2/mu**2 == pytest.approx(1+2*e*j**2/mu**2, abs=1e-12)
    assert kepler_period(a, mu)/kepler_period(aa, mu) == pytest.approx(s**-1.5)
    if drive == 0:
        assert (zz, vv) == (z, v)
    else:
        assert aa < a and ee < e and abs(vv) > abs(v)


def test_repeated_focus_and_release():
    z, v, mu = 1+0j, 1j, 1.
    for _ in range(1000):
        z, v = focus_event(z, v, mu, .5, 2., .01)
    a, e, j = elements(z, v, mu)
    assert a == pytest.approx(.5, abs=2e-9)
    assert e == pytest.approx(-1., abs=4e-9)
    assert j == pytest.approx(sqrt(.5), abs=2e-9)
    assert focus_event(z, v, mu, .5, 0., 1.) == (z, v)


def test_kepler_propagation_refinement():
    z, v = focus_event(1+0j, 1j, 1., .5, 1., 2.)
    a, e, j = elements(z, v, 1.)
    coarse = kepler_segment(z, v, 1., .002, 1000)
    fine = kepler_segment(z, v, 1., .0005, 4000)
    ref = kepler_segment(z, v, 1., .000125, 16000)
    error = lambda x: abs(x[0]-ref[0])+abs(x[1]-ref[1])
    assert error(fine) < error(coarse)/10
    _, ef, jf = elements(*fine, 1.)
    assert ef == pytest.approx(e, abs=1e-6)
    assert jf == pytest.approx(j, abs=1e-12)


def test_semigroup_and_reverse_direction():
    z, v = 1+0j, .2+.8j
    a, _, _ = elements(z, v, 1.)
    first = focus_event(z, v, 1., 2*a, .7, .3)
    twice = focus_event(*first, 1., 2*a, .7, .8)
    once = focus_event(z, v, 1., 2*a, .7, 1.1)
    assert twice == pytest.approx(once)
    assert elements(*once, 1.)[0] > a


@pytest.mark.parametrize("v", [2j, .5+0j])
def test_inapplicable_initial_state(v):
    with pytest.raises(ValueError):
        focus_event(1+0j, v, 1., .5, 1., 1.)
