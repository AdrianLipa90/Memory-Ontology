# MEFE v0.9 — phase dynamics, scalarization threshold and bistable candidate

2026-12-04. Extension of [v0.8](rdss-memory-einstein-field-equations-v0.8.md). Restrict to exact Schwarzschild, Λ0=0, k>0, G=c=1, θ0=±π/2. Linear scalar perturbations decouple from metric perturbations because ∇θ0=0 and F'(θ0)=0. Nonlinear scalar branches below use a fixed Schwarzschild background only. No core law or upstream IDT/RFC changes.

## Linear spectral problem

Define g=−λ_GB sin(θ0)/(k M²). (□−m_eff²)δθ=0, m_eff²=24λ_GB M² sin(θ0)/(kr⁶). In tortoise coordinate r*=r+2M ln(r/(2M)−1), δθ=Σ u_lm Y_lm/r,
∂t²u+H_l u=0, H_l=−∂r*²+V_l,
V_l=(1−2M/r)[l(l+1)/r²+2M/r³−24g M⁴/r⁶].
Energy E=∫(u_t²+u_r*²+V_l u²)/2, E_dot=[u_t u_r*] at boundaries. V_l≥0 for g≤2/3; angular term nonnegative. Negative eigenvalue −σ² gives exponentially growing mode. No universal retention time from this equation.

For static monopole x=2M/r, −[(1−x)y']'=1.5g x²y, y(0)=0, y(1)=1, y'(1)=1.5g. Rayleigh quotient g[y]=∫(1−x)y'²/(1.5∫x²y²), trial y=x gives upper bound 5/3. Numerical nodeless critical solution g_c=1.4512256985246. Positive zero resonance v=r y yields quadratic form H_c≥0 via ∫v²|(u/v)'|²; H_g≥0 for g≤g_c; cutoff of v yields negative form for g>g_c (cutoff cost tends to zero). The resonance is not L². This recovers known spontaneous scalarization (η/M²=2g_c in convention −(∇φ)²/2+ηφ²GB/8), not a novel constant. See Silva et al., https://doi.org/10.1103/PhysRevLett.120.131104 .

## Local diagnostics (executed)

Python/SciPy, M=1, no native execution. Horizon shooting from x=1−d, y=1+c1 d+c2 d², c1=−1.5g, c2=−1.5g(c1−2)/4; DOP853 rtol=1e−11. d=1e−3,1e−4,1e−5,1e−6 roots 1.4512257238493762, 1.4512256985500462, 1.4512256985246432, 1.4512256985246197; first root nodeless in sampled interior.

Finite box Dirichlet lowest eigenvalue of central difference H0:
| g | L=150,h=.2 | L=300,h=.1 | L=600,h=.05 |
|---|---:|---:|---:|
| 0 | .000423317375 | .000107845733 | .000027195568 |
| 1.3 | .000238089714 | .000075291576 | .000022263693 |
| 1.5 | .000043155397 | −.000010388521 | −.000018092469 |
| 1.6 | −.000140522211 | −.000156981971 | −.000157310754 |
| 2.0 | −.001654163990 | −.001654025425 | −.001653982275 |

At finest box, σM=.01254235838 (g=1.6), .04066918090 (g=2), growth times ~79.73M and ~24.59M. Finite box can mask weak instabilities near threshold. Not a decay time or QNM calculation.

Pulse fixture: r* domain [−180,220], u=exp(−((r*−10)/3)²), u_t=0, leapfrog dt=.4h, readout at r*=10. Compare impulse to zero perturbation at same coupling. At t/M=100, |u|= .0001196738554 (g=0), .0053594799806 (g=1.3), .0408193734385 (g=1.6), h=.1. Maximum difference of sampled values with h=.2 and .1 <1.1e−5. Near-critical stable response ~44.8 times uncoupled amplitude at this time; not a universal memory lifetime.

## Fixed-metric nonlinear pitchfork

For θ0=−π/2, λ_GB>0, y=θ−θ0, −[(1−x)y']'=1.5g x² sin y, y(0)=0, y'(1)=1.5g sin y(1). Reflection y→−y is exact. Normalize critical mode w(1)=1. Projection of sin y=y−y³/6+... gives horizon amplitude A_H²=6(g−g_c)∫x²w²/(g_c∫x²w⁴)+O((g−g_c)²), coefficient 6.6500769. Nonlinear shooting:
| g | positive A_H | leading A_H | Q/M=2y'(0) |
|---|---:|---:|---:|
| 1.452 | .07174258245 | .07175767803 | .06411787791 |
| 1.455 | .15826563049 | .15842788600 | .14152025059 |
| 1.46 | .24098305189 | .24155699032 | .21567544267 |
| 1.5 | .56211974205 | .56951984658 | .50659789894 |
| 1.6 | .95676386280 | .99466604739 | .87683111777 |

Negative branch has opposite A_H and Q, same boundary phase. Max boundary residual <1.6e−14, exact sampled reflection symmetry. On the positive nodeless branch 0<y<π, v=ry satisfies H_lin v=(24g M⁴ f/r⁶)r(sin y−y cos y)>0; positive supersolution transform proves nonnegative scalar quadratic form on fixed metric. Higher l only adds nonnegative potential. Not proof of nonlinear stability or coupled metric stability.

## Memory gate

Two scalar profiles under identical external fixed-background data are candidate one-bit storage, not demonstrated retention under distinct prepared histories. Full action reflection leaves sin θ=−cos y and kinetic energy invariant; metric can be identical between signs. No independent gravitational bit readout demonstrated. Need full nonlinear Einstein–scalar–GB branch, hyperbolicity, dynamical preparation/history intervention, sign-sensitive observable, physical coupling calibration. No empirical validation or native PNCS/PNV execution.