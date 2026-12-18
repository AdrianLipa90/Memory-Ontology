# HRO Euler–Bombelli lift v0.2

Author research direction: Adrian Lipa, 2026-12-18. Additive extension of [HRO v0.1](hilbert-reception-operator-v0.1.md), not a replacement of the Hotel or native half-time law.

## Primitive and distinction

Let a = sqrt(|i|^-2) = 1. The literal real exponential sqrt(exp(pi*a)) = exp(pi/2) is not a. The phase-bearing Euler version has roots ±exp(i*pi*a/2) = ±i, both with modulus a=1. For a general positive dimensionless inverse radius a=1/r, these roots still have modulus 1, not a unless r=1. Preserve radius separately under HRO v0.1; do not silently identify an energy or physical scale with a.

## Exact lifted phase

Use q = theta/(2*pi) in full turns. U(q)=exp(2*pi*i*q). At reception the Euler input is q=a/2. The two Bombelli lifts are

    L_b(q)=(q+b)/2, b in {0,1}.
    U(L_b(q))^2=U(q)
    q=2*L_b(q)-b

The branch tag and unwrapped lift are retained. Branch 0 is continuation along the supplied phase lift, not a globally principal complex square root. Both alternatives are candidates, not two independent observed events. For a=1 the two readouts are +i and -i. Neither the sign nor phase of a single amplitude implies a distinct orthogonal quantum ray.

## Half-time, full-time and path

For fixed b, U(L_b(q+1))=-U(L_b(q)), U(L_b(q+2))=U(L_b(q)). Thus 2*pi parent phase advance flips the lift and 4*pi returns its phase representative; the lifted coordinate and occurrence history do not reset. This is a representation of the existing [Hotel half-time contract](../projects/pip-project/IDT_HOTEL_EFFECTIVE_HALF_TIME_V0_2.md), not a derivation of laboratory time or a new clock.

On a typed path with explicitly lifted edge phases q_e, the branch-0 readout of the sum is the product of branch-0 edge readouts. Reverse orientation negates the lift. A closed parent U(1) loop with integer winding w has half-lift readout (-1)^w. Arbitrary changes of branch on individual edges require an explicit branch transport rule. A closed phase representative does not prove occurrence closure, and independent choices of gauge lifts can change sign; a compatible lifted gauge is required. Preserve original occurrence, lineage, source and winding in the existing Hotel owner.

## Fubini–Study and no-go

Global phase is invisible in projective FS distance; +u and -u describe the same ray. Use retained lifts and branch tags to distinguish histories, or a specified relative-phase reference when seeking observability. No claim that the root removes a negative spectrum, derives Lambda, or validates the physical sector. The unwrapped rational reference below does not establish a universal exact representation of arbitrary real phases.

## Implementation and validation

[Reference](../engines/hilbert_euler_lift.py) · [tests](../tests/test_hilbert_euler_lift.py). Rational input turns are exact; float inputs are converted to their exact supplied floating-point rational value. The U(1) readout is approximate except for the four cardinal phases. The implementation reduces modulo one only at the readout, avoiding large-winding trigonometric aliasing.

    python -m unittest discover -s tests -p 'test_hilbert_euler_lift.py' -v

Local isolated CPython execution on 2026-12-18: 11/11 tests PASS, including 2,000 exact parent reconstructions, winding of order 10^50, half/full-time, composition/reversal and variable-radius negative control. Tested Git blob hashes: engine db325343389217658a67257eeb708d016e383a43; tests baeeba6aa5f6e5c471b770dada1f87a12e24e7de. Native PNAML/PNV execution and producer admission are not tested. Core memory law, address hash, and existing Hotel history unchanged.
