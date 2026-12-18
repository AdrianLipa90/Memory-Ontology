"""HRO v0.1: radial/phase split; offline reference, not a native Hotel writer."""
import math


def split_state(values):
    """Return (positive norm, unit vector); reject zero and nonfinite input."""
    z = tuple(complex(v) for v in values)
    if not z or any(not (math.isfinite(v.real) and math.isfinite(v.imag)) for v in z):
        raise ValueError("empty or nonfinite state")
    scale = max(max(abs(v.real), abs(v.imag)) for v in z)
    if scale == 0:
        raise ValueError("zero state has no phase")
    scaled = tuple(complex(v.real / scale, v.imag / scale) for v in z)
    n = math.hypot(*(c for v in scaled for c in (v.real, v.imag)))
    r = scale * n
    if not math.isfinite(r) or r == 0:
        raise ValueError("norm not representable")
    return r, tuple(complex(v.real / n, v.imag / n) for v in scaled)


def reconstruct(radius, unit):
    """Invert the split up to floating-point precision; never infer a lost radius."""
    unit = tuple(complex(v) for v in unit)
    if not math.isfinite(radius) or radius <= 0:
        raise ValueError("positive finite radius required")
    if not unit or any(not (math.isfinite(v.real) and math.isfinite(v.imag)) for v in unit):
        raise ValueError("empty or nonfinite unit state")
    if not math.isclose(math.hypot(*(c for v in unit for c in (v.real, v.imag))),
                        1.0, rel_tol=1e-12, abs_tol=1e-12):
        raise ValueError("unit state required")
    result = tuple(complex(radius * v.real, radius * v.imag) for v in unit)
    if any(not (math.isfinite(v.real) and math.isfinite(v.imag)) for v in result):
        raise ValueError("reconstructed state not representable")
    return result


def phase(z):
    """Scalar projection onto U(1), not an occurrence identity."""
    return split_state((z,))[1][0]
