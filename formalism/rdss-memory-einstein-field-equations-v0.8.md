# MEFE v0.8 — metric backreaction and geodesic observables

2026-12-03. Continuation of [v0.7](rdss-memory-einstein-field-equations-v0.7.md). Restrict to the scalar–Gauss–Bonnet branch, no other matter fields, Lambda0=0, G=c=1, k>0 fixed. Perturbative regular asymptotically flat branch connected to Schwarzschild, fixed ADM mass M. This independently recovers a known metric correction, not new physics by itself.

## Reduced variation

Set ds²=−N²B dt²+dr²/B+r²dΩ², A=N²B, F=sin(theta), lambda=lambda_GB. The curvature identity Nr² GB=4[(B−1)(NB'+2BN')]' gives the reduced Lagrangian, modulo boundaries and an overall constant:
L=2N(1−B−rB')−kNr²B theta'²−4lambda F_r(B−1)(NB'+2BN').
Vary N,B:
- 0=2(1−B−rB')−kr²B theta'²−4lambda F_r(B−1)B'+8lambda[F_r B(B−1)]'.
- 0=2rN'−kNr² theta'²+4lambda N F_rr(B−1)+4lambda F_r N'(1−3B).
- scalar: 2k(Nr²B theta')'+lambda Nr² cos(theta) GB=0.
Angular equation follows from diffeomorphism identity in the regular exterior when other equations hold.

## Perturbative solution

x=r/M, f=1−2/x, epsilon=lambda/(kM²), C=cos(theta_inf), zeta=lambda² C²/(2kM⁴). Fixed k and boundary phase. P=1/x+1/x²+4/(3x³), theta=theta_inf+epsilon C P+O(epsilon²). B=f+zeta b+O(epsilon³), N=1+zeta d+O(epsilon³), A=f+zeta a2+O(epsilon³). Derivatives below with respect to x.
2(xb)'=−2x² f P'²−8P'(f−1)f'+16[P'f(f−1)]';
2xd'=2x²P'²−8P''(f−1).
Integrate with xb→0 and d→0 at infinity:
- a2=(1/(3x³))(1+26/x+66/(5x²)+96/(5x³)−80/x⁴).
- b=(1/x²)(1+1/x+52/(3x²)+2/x³+16/(5x⁴)−368/(3x⁵)).
- d=−1/(2x²)−4/(3x³)−7/x⁴−64/(5x⁵)−24/x⁶.
a2=b+2fd. Literature match: Yunes & Stein 2011, https://doi.org/10.1103/PhysRevD.83.104002 , with alpha3=lambda C/(16pi), beta=2k/(16pi), kappa_lit=1/(16pi). Do not expand 1/B about the unshifted horizon. O(epsilon³) terms are generally not O(zeta²) for periodic coupling. C=0 admits exact constant-phase Schwarzschild, stability and other branches open.

## Observables at fixed ADM mass

Leading shifts:
- r_H/M=2−49 zeta/40, a2(2)=b(2)=49/80.
- M kappa_H=1/4+73 zeta/480, from N B'_r/2.
- r_ph/M=3−961 zeta/810, from r A'_r−2A=0.
- r_ISCO/M=6−16297 zeta/9720, from r A A''_r+3A A'_r−2r A'_r²=0.
- b_crit/M=3 sqrt(3)(1−4397 zeta/21870).
- M Omega_ISCO=(1+32159 zeta/87480)/(6 sqrt(6)).
All expressions omit O(epsilon³); geodesics assume minimal test-particle coupling; b_crit is asymptotic impact parameter, not a generic image radius.

## Executed diagnostic

Local SymPy/SciPy, normalized units. Exact symbolic scalar and both metric residuals vanish at stated perturbative orders. Independent integration of b,d from infinity at 61 geometric points in [2,100], max absolute error 2.220446049250313e−16 for each. Root checks of truncated polynomials versus leading shifts:

| zeta | horizon error | photon error | ISCO error |
|---|---:|---:|---:|
| .01000 | 1.8907391e-4 | 1.3592607e-4 | 1.0351573e-4 |
| .00500 | 4.6723674e-5 | 3.3664668e-5 | 2.5740535e-5 |
| .00250 | 1.1614124e-5 | 8.3772225e-6 | 6.4180026e-6 |
| .00125 | 2.8952614e-6 | 2.0894780e-6 | 1.6023697e-6 |

These root errors scale as zeta² for the truncated expressions, not a bound on the omitted full-theory orders. No nonlinear metric integration or empirical validation, no native PNCS/PNV execution.

## Memory gate

At fixed M, theta_inf, lambda and k, the difference of first-order scalar profiles solves (x² f Delta theta')'=0. The homogeneous solutions are constant and ln f; horizon regularity eliminates ln f, fixed asymptotic phase eliminates the constant. At second order the homogeneous metric freedoms shift mass and lapse normalization, fixed by boundary data. Therefore no independent static history parameter has been demonstrated in this regular perturbative branch. The asymptotic phase is a boundary datum, not evidence of historical memory. Next: time-dependent perturbations, retention times and stability, or explicit physical topological carrier and independent coupling; distinguish memory effects from established scalar–GB gravity. No core Memory Ontology or upstream IDT/RFC mutation.
