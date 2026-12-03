# MEFE v0.3 — projective geometry and discrete Collatz entropy

2026-12-03. Candidate specialization of [v0.2](rdss-memory-einstein-field-equations-v0.2.md), [FOLD–Collatz](fold-collatz-memory-dynamics-candidate-v0.4.md) and [V32 mechanics](rdss-book-v32-mechanics-crosswalk.md). Core ontology and PNCS/PNV authority unchanged.

## Exact conditional geometry

Take the normalized product Ψ=ψ(δ)⊗χ(q), ψ_j=exp(iδ_j)/√36, χ=(1,exp(q))/√(1+exp(2q)), q=ln r. The FS metric on product states is additive: mixed terms in ⟨dΨ|dΨ⟩ cancel those in |⟨Ψ|dΨ⟩|². Direct differentiation gives ⟨χ|∂rχ⟩=0, ||∂rχ||²=(1+r²)⁻². Thus ds_FS²=h_ab dδ^a dδ^b+dq²/(4 cosh² q), h=(I−11ᵀ/36)/36. Radial inversion r→1/r is implemented by unitary basis swap and is an isometry. With the **chosen common normalization** α, K_qq=α/(4 cosh² q), hence local ξ=α/4 at q=0. s=atan(exp(q))−π/4, ds/dq=1/(2 cosh q), gives K=α diag(h,1) in (δ,s). 35 projective phase coordinates plus one radial coordinate; not the original 36 phase lanes or a Lorentzian metric. The tensor product and common normalization are constitutive choices.

## Exact finite entropy and interpolation ambiguity

N₀ uniform on 1..64. Accelerated map C(n)=n/2 for even n, (3n+1)/2 for odd n. If c_y(k) counts initial integers reaching y after k steps, I_k=Σ_y c_y(k) log₂(c_y(k))/64, in bits. Determinism implies nondecreasing conditional entropy bounded by 6 bits; no Collatz conjecture claim. Tagged parity histories permit inversion on admitted images.

Executed sequence k=0..12: 0, .34375, .5117951172213042, .871475586106521, 1.166081101298292, 1.4591262185195961, 1.674351804626117, 1.8809030694522675, 2.17912441831446, 2.337429854014415, 2.5114829190457013, 2.751221875540867, 3.0080744051931676.

L=ln φ, x=|q|/L, k=floor(x), t=x−k. I(q)=I_k+(I_{k+1}−I_k) f_k(t), f_0=6t²−8t³+3t⁴, f_{k≥1}=10t³−15t⁴+6t⁵, constant beyond k=12. This even C² monotone interpolation yields I''(0)=12 I₁/L²=17.81358666535831. Using the quintic also in the first interval preserves all data but gives I''(0)=0. Thus discrete entropy alone does not fix radial mass.

## Field equations and identifiability

Keep v0.2 balance law and V=β(1+η a m_s)S_rel+λ a m_s I(q). In canonical coordinate α □_g s=∂_sV=2 cosh(q) λ a m_s I'(q). In q, K_qq □_g q+K'_qq(∇q)²/2=∂_qV. At the coherent minimum, squared inverse-length masses Mδ²=2κβ(1+ηa*m_s)/(α(1+ε)), Ms²=4λa*m_s I''(0)/α. Optional isotropic Hessian matching at a chosen equilibrium gives λ/β=κ(1+ηa*m_s)/(2(1+ε)a*m_s I''(0)); this is an additional condition, not a prediction or a requirement of FS geometry.

If ℓ is the only length, β=B/ℓ², λ=L_c/ℓ², b_R=B_R/ℓ, γ=G_R/ℓ in c=1 units. Dimensionless coefficients and ℓ remain free. Distinct choices obey the same covariance and target metric; A=i and |i|⁻²=1 do not independently fix Λ or energy coupling. Fitting ℓ to Λ is not prediction.

## Local numerical diagnostic, executed

Histories start a=.2 at τ=−2, decay γ=.1; B has one supplied recall at τ=−1 with η_R Q=.4, A none. At τ=0 a_A=.1637461506155964, a_B=.46018265758374166. Same q=.22, sdot=0, r_f=.5, δ=0. α=1, λ=.4, m_s=.7, Λ₀=.5 (ℓ=1), w=1/3, b_R=.3, γ=.1. Initial H determined separately from Friedmann. DOP853, t=0..4, 801 output samples, atol=rtol/100; canonical s coordinate and v0.2 fluid exchange; track expansion work.

| rtol | max Friedmann residual | max ledger residual | minimum fluid density |
|---|---:|---:|---:|
| 1e-7 | 1.6114577e-8 | 1.6163252e-8 | .00042456128 |
| 1e-9 | 6.1799614e-10 | 6.1927496e-10 | .00042456130 |
| 1e-11 | 3.8985538e-12 | 3.9191983e-12 | .00042456130 |

At tightest tolerance q_A(4)=−.01498199534, q_B(4)=.00365818777; H_A=.40855997463, H_B=.40855938838. Initial ΔR=.0708376135141. Coupling-off λ=0 ablation max absolute active trajectory difference 2.220446049250313e-16. Independent FS radial finite differences at 61 points q∈[−3,3], step 1e-5, max error 1.3799045239792918e-11. Python/SciPy local diagnostic, not native PNV or production runtime. Synthetic recall input and normalized model units; no observational or physical calibration, no general reservoir positivity or spatial perturbation stability proof. Numerical agreement verifies this chosen model only.

References: Kolodrubetz et al., Physics Reports 697 (2017), https://doi.org/10.1016/j.physrep.2017.07.001; internal source links above. Next: independent physical energy constitutive law and spatial perturbations.
