# MEFE v0.4 — IDT/RFC clock, source and active gravitational mass

2026-12-03. Candidate extension of [v0.3](rdss-memory-einstein-field-equations-v0.3.md). Read-only upstream sources: [IDT README, gate 01K](https://github.com/AdrianLipa90/Informational-Dynamics-of-Time/blob/main/README.md), blob 63b44be5a07951b93e859a4135c86a2979fd43a0; [RFC README, RF-N1](https://github.com/AdrianLipa90/Relational-Field-Closure/blob/main/README.md), blob a06d18b8705c0347cc5aa5de135e9a4a8e0d99ad. IDT admitted frontier remains Memory; RFC independent source and Einstein closure remain OPEN. No upstream promotion.

## Clock and physical scale

RFC supplies N_R=phi_x/phi_ref>0, Phi_R=c² ln N_R, and phase-clock length ell_phi=c/|omega|=hbar c/E for a calibrated E=hbar|omega|. With the RFC static zero-shift metric ds²=−N_R² c²dt²+h_ij dx^i dx^j, proper time of a stationary observer obeys dτ=N_R dt. The v0.2 memory law then becomes ∂_t a=N_R[b_R(1−a)−γa] for proper-time rates. Constant rates/lapse imply a(t)=a_*+(a(0)−a_*)exp[−N_R(b_R+γ)t]. This is coordinate-time reparametrization, not extra local clock dynamics. Identifying IDT clocks with physical clocks requires calibration.

## Exact conditional Einstein source

Let n be unit timelike normal, D the spatial connection, u=ln N_R, rho_E=T_nn and P=h^ij T_ij (energy densities). Static geometry gives R_nn=D²N_R/N_R. The trace-reversed Einstein equation gives

D²u+|Du|² = κ_E (rho_E+P)/2 − Λ₀, κ_E=8πG/c⁴.

For the v0.3 target metric K_AB and coordinates y=(δ,s), define Y=K_AB(n·∂y^A)(n·∂y^B), Z=K_AB D_i y^A D^i y^B. Then κ_E rho_E^s=(Y+Z)/2+V, κ_E P^s=3Y/2−Z/2−3V, and κ_E(rho_E^s+P^s)/2=Y−V. Static scalar gradient contributions cancel from the active lapse source, but not from all field equations. Static scalar fields and a fluid at rest give

D²u+|Du|² = κ_E(rho_E^m+P^m)/2 + κ_E(1+3w)rho_f/2 − V − Λ₀.

A positive potential alone has a negative active source, not extra attraction. The equation assumes Einstein dynamics; it is not an independent RFC derivation of the matter source. Other metric components, constraints and boundary conditions remain necessary.

## Equal local energy memory comparison

At fixed other source terms, ΔV=m_s Δa(βη S_rel+λ I). If compensated by the fluid, κ_E Δrho_f=−ΔV, then ΔR_nn=−3(1+w)ΔV/2, ΔR=3(1+w)ΔV. For w=1/3 the respective factors are −2 and +4. These are local source comparisons, not two global static solutions; full constraints, fluid equilibrium and boundary conditions must be enforced. Static lapse cannot be assumed for a nonstationary history with nonzero memory update. Equal physical energy alone does not imply equal pressure or full stress tensor.

## IDT curvature and energy identifiability

IDT exports J_pi=(ln2)I_pi and Xi_I=J_pi/A_rel, with A_rel a positive calibrated area. RFC candidate source coefficients beta_I and alpha_I remain open. A conditional choice A_rel=a_H², a_H=ell_phi/√6, yields Xi_I=6 J_pi E²/(hbar² c²). If a cubic cell contains nu excitations of energy E, rho_E=nu E/a_H³, E_P=√(hbar c⁵/G), then

κ_E rho_E/Xi_I = (8π√6 nu/J_pi)(E/E_P)², J_pi>0.

Area choice and occupation law are model assumptions; this ratio is not universally fixed by geometry or A=i. A separate carrier law is needed. In the weak-field dust sector, after subtracting background, S_R=κ_E rho_E/2. A potential-only identification V=b_I Xi_I implies beta_I=−b_I in the lapse equation and alpha_I=+b_I in the effective cosmological term for that contribution only. This is a sign relation, not independent calibration. Do not double count V as both stress and Lambda. Metric-dependent Xi_I requires its own action variation; spacetime-dependent vacuum terms need exchange for Bianchi consistency. IDT relative information and Collatz conditional entropy remain distinct absent an explicit map.

## Local numerical checks (executed)

Static de Sitter: f=1−H²r², N=√f, h_rr=1/f, H=.3, r=.3..2.6 (401 samples). Exact D²N/N=−3H². Central flux differences. Cartesian six-neighbour stencil: u=.1 sin x+.08 cos(2y)+.03 z², 23³ samples over [−.8,.8]³; compare stencil applied to exp(u), divided by exp(u), to analytic Δu+|grad u|². Manufactured Cartesian field is not a full Einstein solution.

| radial step | de Sitter max error | Cartesian step | stencil max error |
|---|---:|---|---:|
| .04 | 4.05002043e-4 | .1 | 1.38383477e-3 |
| .02 | 1.01248906e-4 | .05 | 3.46571613e-4 |
| .01 | 2.53121275e-5 | .025 | 8.66812935e-5 |
| .005 | 6.32802644e-6 | .0125 | 2.16727253e-5 |

Second-order convergence in both fixtures. Local compensated source control ΔV=.07 and w=0,1/3,1: ΔR_nn=−.105,−.14,−.21 and ΔR=.21,.28,.42. Python/NumPy local diagnostic, normalized units. No native PNCS/PNV execution, independent matter-source derivation, cosmological fit, physical calibration, or spatial perturbation stability proof. No changes to upstream IDT/RFC or Memory Ontology core. Next gate: source carrier constitutive law and independent pressure/energy calibration, followed by spatial solutions and perturbations.
