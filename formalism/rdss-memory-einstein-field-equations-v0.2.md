# RDSS Memory–Einstein Field Equations (MEFE v0.2)

2026-12-03. Candidate extension of the [V32 source mechanics](rdss-book-v32-mechanics-crosswalk.md), [FOLD–Collatz](fold-collatz-memory-dynamics-candidate-v0.4.md) and [ISO-51–62](rdss-interdisciplinary-isomorphism-index-v0.1.md). No change to the substrate-neutral core, native authority or physical evidence status. Author's principle: information and its mass curve potential; potential directs information.

## Constitutive choice

Units c=1, signature (-+++), κ_E=8πG/c⁴ before unit conversion; Λ₀=|i|⁻²/(2ℓ²), constant ℓ. CIEL semantic mass m_s=.25e+.25z+.20d+.15P+.15b is fixed. N=36, h=(I−11ᵀ/N)/N, κ=ln2/(24π), S_rel=−κ ln[(|mean exp(iδ)|²+ε)/(1+ε)]. Let q=ln r and I(q) denote a declared smooth interpolation of Collatz conditional entropy. V=β(1+η a m_s) S_rel+λ a m_s I(q). All couplings require calibration.

Unlike the conservative v0.1 variant, accessibility a is an internal scalar carried by a perfect fluid, not a propagating independent kinetic field. Remove its kinetic term and do not simultaneously enforce the old Euler–Lagrange equation. Set y=(δ,q), K=diag(αh,ξ) on the projective quotient, D=K_AB ∇y^A·∇y^B. u·u=−1, p_f=wρ_f, 0<w<1, P=g+u⊗u.

- u·∇a=b_R(1−a)−γa, b_R=ν η_R Q_R; both rates nonnegative and constant in the diagnostic. This preserves [0,1] and a*=b_R/(b_R+γ) if the sum is positive. Without forgetting a finite pulse with integral b_R = −ln(1−η_R Q_R) reproduces the recall jump for η_R Q_R<1.
- K_AB □_g y^B=∂_A V.
- κ_E T^s_μν=K_AB ∂_μy^A ∂_νy^B−g_μν(D/2+V).
- κ_E ∇^μ T^s_μν=−V_a ∂_νa, V_a=m_s(βη S_rel+λ I).
- T^f=(ρ_f+p_f)u⊗u+p_f g, J_ν=κ_E⁻¹ V_a ∂_νa; ∇^μ T^f_μν=J_ν.
- u·∇ρ_f+(ρ_f+p_f)∇·u=−κ_E⁻¹ V_a u·∇a.
- (ρ_f+p_f)u·∇u_ν+P_ν{}^μ∂_μp_f=P_ν{}^μJ_μ.
- G+Λ₀g=κ_E(T^m+T^s+T^f), independently conserved ordinary matter.

The equal and opposite divergences give covariant total conservation. This closes phenomenological balance equations, not a microscopic action or entropy law. Reservoir positivity, rate calibration, variable semantic mass, and well-posedness remain open.

## Linear sector

At δ=0 modulo common phase, q=0, a=a*, I(0)=I'(0)=0, I''(0)=I₂>0, S_rel=κ δᵀhδ/(1+ε)+O(δ⁴). For fixed local metric the 35 projective phase modes have squared inverse length Mδ²=2κβ(1+ηa*m_s)/(α(1+ε)); radial Mq²=λa*m_s I₂/ξ. Positive kinetic coefficients and nonnegative squared masses imply no ghost/tachyon in this limited sector. Memory perturbation decays as exp[−(b_R+γ)τ]. J is higher than linear here. Fluid acoustic speed √w. This is not full gravitational stability.

## Executed synthetic FLRW diagnostic

Flat FLRW, δ=0, I=q²/2, r_f=κ_Eρ_f, E_s=ξ qdot²/2+V, p_s=ξ qdot²/2−V.
3H²=Λ₀+r_f+E_s; Hdot=−[(1+w)r_f+ξ qdot²]/2; qddot=−3H qdot−λm_s a q/ξ; r_fdot=−3H(1+w)r_f−V_a adot. Scalar continuity has +V_a adot. Define J_exp integral of 3H[(1+w)r_f+ξ qdot²]; conserved ledger r_f+E_s+J_exp.

Normalized parameters ξ=1, λ=.4, m_s=.7, Λ₀=.03, w=1/3, b_R=.3, γ=.1, q0=.6, qdot0=0, r_f0=.5. Histories represented by a0=.2 and .8; H0 separately set by positive Friedmann root. Integrate t=0..8 using classical RK4. Local Python numerical diagnostic; no production code or native run. Full events not replayed; a0 represents retained history.

| dt | max constraint residual | max ledger residual | min fluid density |
|---|---:|---:|---:|
| .020 | 3.40434516e-9 | 2.38610243e-11 | .0018157361 |
| .010 | 2.09464342e-10 | 1.47926116e-12 | .0018157363 |
| .005 | 1.29892358e-11 | 9.40358902e-14 | .0018157363 |

At dt=.005 q_A(8)=−.06817584928, q_B(8)=−.11946175841, H_A(8)=.10608201487, H_B(8)=.10635035916. a_A(8)=.72758078781, a_B(8)=.75203811020. λ=0 ablation (S_rel=0) yields exact numerical equality of active trajectories (q,qdot,r_f,H) in this diagnostic. Initial ΔR=.12096 normalized. No physical or native benchmark.

Trace: R=4Λ₀−κ_E T^m+D+4V+κ_E(1−3w)ρ_f. Radiation-like reservoir w=1/3 contributes zero direct trace. Holding other terms fixed yields ΔR=4m_s Δa(βη S_rel+λ I). General comparison requires all source differences and Einstein constraints. This does not establish that actual semantic information carries physical mass or that Quipu differs from ΛCDM.

External context: [energy exchange between relativistic fluids](https://doi.org/10.1140/epjc/s10052-022-10168-5). Native PNCS/PNV remains target; no new runtime. 
