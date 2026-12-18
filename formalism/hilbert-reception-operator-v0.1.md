# Hilbert Reception Operator (HRO) v0.1

Research direction: Adrian Lipa, 2026-12-18. Additive representation contract and offline reference; no change to the core memory law or native producer.

## Placement

Identity -> reception ζ₀ = |i|⁻²/2 -> radial/phase split -> existing orbital addressing, Euler–Bombelli branch lift and typed transport -> retained history. HRO is a chart on a nonzero state, not a new Hotel, identity, clock, scheduler, mandatory admission guard or guest register. The Hotel remains the history; a reception record is a view of the existing occurrence. See [Hotel definition](../projects/pip-project/HOTEL_INDEX.md) and [active half-time](../projects/pip-project/IDT_HOTEL_EFFECTIVE_HALF_TIME_V0_2.md).

## Scalar contract

For z in C× let r=|z|>0. Define the factor sqrt(|z|⁻²)=1/r, with the positive square root, and N(z)=z/r. Then N(z) lies in U(1), N(N(z))=N(z), and N(zw)=N(z)N(w). N alone loses the radius. The pair R(z)=(r,N(z)) is a continuous group isomorphism C× -> R_{>0} × U(1), with inverse (r,u) -> ru. In exact arithmetic these maps are inverse. For i, the factor is 1; i⁻²=-1 is a different expression. Zero has no defined phase; reject it, do not invent a room or identity. The relational zero ζ₀=1/2 is not the zero vector.

## State-space and Fubini–Study

For Ψ in C^d minus the zero vector, R_d(Ψ)=(||Ψ||, Ψ/||Ψ||). This is a smooth radial/spherical decomposition with inverse r u, not a group isomorphism for d>1. Normalize the complete vector (including the 36-lane profile), not each lane. Preserve relative amplitudes and global phase in the unit-vector carrier. Project to rays only for the FS observable: d_FS=arccos(|<u,v>|). This projection identifies global phase and radial scale and cannot be inverted without additional information. It does not establish energetic equivalence.

## Path/occurrence contract

Reuse the orbital address A=(Q,Γ,O,φ,s,B,Π). The radial norm is a representation field, not the semantic scale s, mass, provenance, or winding. Retain the original occurrence ID, full amplitude, phase lift, winding, branch lineage and source in the existing owner. A circular coordinate alone cannot recover any of those. For scalar nonzero edges, phase(z_e) is an optional U(1) realization; product on a closed oriented loop is gauge invariant under endpoint phase changes and inverse edges use complex conjugation. Do not promote a carrier-closed loop to occurrence closure. No changes to the canonical address hash, existing history or 2π/4π clock.

## No-go and numeric boundary

HRO is a normalization/coordinate map, not a physical energy operator. It cannot remove negative spectrum by reparametrization, derive Lambda, or certify a physically realizable state. Physical units, a calibrated Hamiltonian and spectral conditions remain separate. In floating point use scaled hypot rather than directly squaring or inverting a tiny norm. Nonrepresentable norms and nonfinite values fail explicitly; round trips are approximate (subnormal values can have quantization loss).

## Reproduce

    python -m unittest discover -s tests -p 'test_hilbert_reception_operator.py' -v

[Reference implementation](../engines/hilbert_reception_operator.py) · [Tests](../tests/test_hilbert_reception_operator.py). No native PNV/PNAML writer or live Hotel integration is claimed by this reference.


## Additive Euler–Bombelli extension

[HRO v0.2](hilbert-reception-euler-lift-v0.2.md) defines the exact tagged phase-root lift, 2π/4π representation, and no-go conditions. The radial split above remains unchanged.
