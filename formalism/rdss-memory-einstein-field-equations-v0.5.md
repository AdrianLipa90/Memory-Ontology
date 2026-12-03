# MEFE v0.5 — material memory carrier, spherical equilibrium and slow rotation

2026-12-03. Candidate constitutive branch of [v0.4](rdss-memory-einstein-field-equations-v0.4.md); keeps CIEL semantic mass m_s and Memory Ontology core unchanged. No upstream IDT/RFC theory admission or native runtime change.

## Material energy and conservation

Assume a conserved particle current ∇_μ(nu^μ)=0, u·u=−1, memory accessibility a∈[0,1], and carrier energy per particle E(a,m_s)=m₀c²+E_* a m_s. E_*≥0 is a NEW physical energy parameter, not derived from A=i or IDT. Cold EOS ρ_E=n E+Kn², K>0, p=n(∂ρ_E/∂n)_{a,m_s}−ρ_E=Kn²; T^c=(ρ_E+p)u⊗u+pg. Frozen sound speed c_s²/c²=2Kn/(E+2Kn)<1. Active source ρ_E+3p=nE+4Kn². Weak-field, low-pressure isolated carrier contribution Δ(∇²Φ)=4πG n E_* a m_s/c² relative to a=0 at fixed n. Unlike the v0.4 positive vacuum-like potential, this term is dust-like at fixed memory. Do not count the same energy twice in V and T^c.

With e_th(s_b) added per particle and T_b=∂e_th/∂s_b, first law d(ρ_E/n)=−p d(1/n)+T_b ds_b+E_*d(a m_s). If ∇^μT^c_μν=J_ν, proper-time balance is T_b dot{s_b}+E_*d(a m_s)/dτ=W, W=−c u^ν J_ν/n using x⁰=ct. A sole exchange partner must have divergence −J. Without energy supply/entropy flux, T_b>0 and nonnegative entropy production prohibit spontaneous energy-increasing consolidation. Actual carrier, microscopic relaxation law, energy calibration and full entropy balance OPEN. Subsequent equilibrium uses frozen memory (not ongoing recall/forgetting), no exchange, zero thermal energy.

## Static spherical and rotational specialization

G=c=1; use coherent scalar minimum δ=q=0 with V=0, I(0)=0. μ=m₀+E_* a m_s, ρ_E=μ n+Kn², p=Kn². For ds²=−e^{2ν}dt²+dr²/f+r²dΩ₂², f=1−2M(r)/r−Λ₀r²/3:
- M'=4πr²ρ_E; ν'=(M+4πr³p−Λ₀r³/3)/(r² f).
- p'=−(ρ_E+p)ν'; n'=−(μ+2Kn)ν'/(2K); N'=4πr²n/√f.
- Exact hydrostatic integral e^ν(μ+2Kn)=e^{ν(R)}μ.
- Regular centre; R first n=0 within f>0; vacuum match without surface layer yields Kottler exterior f_ext=1−2M_*/r−Λ₀r²/3. Λ₀→0 (ℓ→∞) recovers Schwarzschild. Exterior carries no independent memory label at fixed M_*, Λ₀. ADM mass interpretation only in asymptotically flat limit.

For Λ₀=0, uniform slow rotation Ω, metric cross term −2ωr²sin²θ dt dφ, barω=Ω−ω, j=e^{−ν}√f. Hartle equation (r⁴j barω')'+4r³j'barω=0, j'/j=−4πr(ρ_E+p)/f. Centre barω finite and derivative zero. At R normalize j(R)=1. J=R⁴ barω'(R)/6; Ω=barω(R)+R barω'(R)/3; I_rot=J/Ω. Exterior ω=2J/r³ equals linear-in-spin Kerr component. Full Kerr quadrupole, second-order deformation, stellar stability and horizon physics are not derived.

## Executed synthetic diagnostic

Two prepared histories from v0.3: initial a=.2 at τ=−2, decay γ=.1; B has a supplied recall at −1 with η_R Q=.4. At τ=0, freeze a_A=.1637461506155964 and a_B=.46018265758374166. No physical event replay. Set K=m₀=G=c=1, E_*m_s=.25, Λ₀=0. Match N=.12 via central-density shooting (Brent bracket [.001,.16]); solve TOV + first-order Hartle with DOP853, r₀=1e−6, max step .04, atol=rtol/100. Normalize lapse at surface. Use dimensionless model units; local Python/SciPy diagnostic only, not production/native implementation.

| Quantity | A | B |
|---|---:|---:|
| n_c | .09604213465540512 | .1393138804417833 |
| μ | 1.040936537653899 | 1.1150456643959354 |
| N | .11999999999998356 | .12000000000025837 |
| M_* | .11755566883866357 | .12449799814230052 |
| R | .9787359080178764 | .8638909743679999 |
| M_*/R | .12010969238549328 | .14411309046651402 |
| I_rot | .03369907061626011 | .0286402690671333 |
| max c_s²/c² | .155783477639488 | .19992327888987885 |

At rtol=1e−11, max N mismatch 2.59e−13, hydrostatic invariant error 1.11e−14, independent Hartle flux integral error 2.62e−12. Tightening rtol from 1e−9 changes ΔM by 3.39e−12 and ΔI by 2.55e−11. Both sampled interiors f>0. Ablation E_*m_s=0: max absolute difference across M,R,I,N=0. Delta M=.006942329303636946; Delta I=−.005058801549126812. These compare equal particle number, NOT equal total energy or identical stress tensors. Energy supplied during preparation and changes in binding must be accounted for. No measured gravitational effect, independent calibration, full radial/rotational stability test or native PNV execution.

## Interpretation

The source law is a candidate model of ordinary physical carrier energy conditioned by memory. GR already gravitates this energy. Identical full stress-energy plus identical gravitational initial/boundary data do not become distinguishable merely by relabeling meaning. Next gate: independent carrier spectroscopy/energy accounting and discrimination from conventional internal energy; second-order rotation and radial perturbations only after specifying the physical model.

Sources: [RDSS V32 source mechanics](rdss-book-v32-mechanics-crosswalk.md); [MEFE v0.3](rdss-memory-einstein-field-equations-v0.3.md); [relativistic fluids](https://academic.oup.com/book/56195/chapter/443489113); [TOV and Hartle equations](https://academic.oup.com/mnras/article/384/4/1711/960810).
