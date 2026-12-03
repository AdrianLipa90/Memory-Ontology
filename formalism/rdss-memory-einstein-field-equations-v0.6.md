# MEFE v0.6 — phase gap, thermodynamic gate and exact stellar mass response

2026-12-03. Candidate extension of [v0.5](rdss-memory-einstein-field-equations-v0.5.md), [v0.4 IDT/RFC interface](rdss-memory-einstein-field-equations-v0.4.md) and [v0.3 FS geometry](rdss-memory-einstein-field-equations-v0.3.md). Core ontology unchanged. No canonical promotion or runtime change.

## Phase energy bridge

Constitutive choice: independent two-level material cells with fixed positive gap D=E1−E0 and fixed active fraction m_s in [0,1]; active-cell population a, inactive cells in the ground state. Average excited population p_e=a m_s. This is not derived from semantic accessibility. For a coherent pure active cell with 0<p<1, psi=(sqrt(1−p),sqrt(p) exp(i phi)), H=E0 I+D |1><1|. Schrödinger evolution in local proper time gives phi_dot=−D/hbar, hence E_*=D=hbar |phi_dot|. At constant frequency D=hbar |unwrapped Delta phi|/Delta tau. The algebraic Euler–Bombelli angle alone supplies neither a physical clock nor an energy. Static IDT/RFC lapse gives d tau=N_R dt, omega_ref=N_R omega_local, subject to clock calibration. H→H+C I leaves ray dynamics invariant; the absolute baseline rest energy is not inferred. A diagonal thermal cell has no observable relative phase; calibrate the gap on a coherent cell with the same Hamiltonian.

Exact pure-state FS metric ds²=dp²/[4p(1−p)]+p(1−p)dphi². Under p=(1+exp(−2q))⁻¹, radial term dq²/(4 cosh²q), matching v0.3. Identification of FOLD q with accessibility is not established; mixed-state geometry is distinct. Material energy mu=m0 c²+D a m_s; no double counting in scalar potential.

## Thermal gate

A single passive positive-temperature weak-coupling equilibrium bath with fixed gap obeys b/gamma=exp(−D/(k_B T)), a_dot=b(1−a)−gamma a, a_*=1/(1+exp(D/(k_B T))). Thus D>0 requires b<gamma. The earlier illustrative rates b=.3, gamma=.1 imply D/(k_B T)=−1.0986122886681096; that pair cannot describe a passive positive-gap cell at positive T. Driven preparation or a different reservoir model is required; earlier phenomenological tests remain valid within their stated assumptions.

For one active cell S=−k_B[a ln a+(1−a)ln(1−a)], Q_dot=D a_dot (fixed Hamiltonian). Let x=b(1−a), y=gamma a. Then S_tot_dot=S_dot−Q_dot/T=k_B(x−y)ln(x/y)≥0. Work and entropy fluxes for all reservoirs must be included when driven. Neither S nor the gap is Collatz conditional entropy or a semantic mass measurement.

## Exact conditional TOV first variation

Use G=c=1, Lambda0=0, rho_E=mu n+Kn², p=Kn², uniform frozen memory, fixed K, regular differentiable family with n(R)=0. f=1−2M(r)/r, lapse exp(nu) normalized at infinity; N=integral 4pi r² n/sqrt(f) dr. Hydrostatic integral mu_inf=exp(nu)(mu+2Kn). Define B=exp(nu)/sqrt(f), B(R)=1, B'=4pi r B(rho_E+p)/f. Then
- delta M'=4pi r²[(mu+2Kn)delta n+n delta mu].
- delta N=integral 4pi r²[delta n/sqrt(f)+n delta M/(r f^(3/2))] dr.
- Multiply delta M' by B, integrate by parts, and use rho_E+p=n(mu+2Kn). Surface terms from the moving radius vanish since n and rho_E vanish at R.
- Exact result: delta M_*=mu_inf delta N+delta mu integral exp(nu) dN.

At fixed N, restoring SI, dM_phys/da=(D m_s/c²) integral exp(nu) n dV_proper. Positive, strictly below N D m_s/c² in a nontrivial regular static positive-density/pressure star with lapse normalized at infinity. The correction is ordinary gravitational redshift/binding. This is a family derivative, not a time-evolution or stability proof.

## Executed diagnostics

Local Python/SciPy, normalized units hbar=k_B=G=c=K=1, not native. Thermal example D=1.3, T=.8, gamma=.4, b=.07876467008167763, a(0)=.9; 1001 samples over 0..20. a_*=.16451646289656316, total entropy production/k_B=1.3171616525113712, minimum sampled entropy rate/k_B=9.079720033576983e-9. Coherent phase test p=.3, 201 samples over 0..10: max phase error 4.440892098500626e-16, energy drift 3.3306690738754696e-16.

TOV matched N=.12, mu=1.08; DOP853 rtol=2e-12, atol=2e-14, r0=1e-6, max step .025, Brent shooting. Base M=.12126515887954073, R=.9181987536801675, n_c=.11610904983856522. Independent redshift-weighted N integral A=.09359533511604516. Centered finite differences:

| h | derivative | absolute error |
|---|---:|---:|
| .01 | .09359056432060864 | 4.770795436523367e-6 |
| .005 | .09359414314047271 | 1.1919755724537628e-6 |
| .0025 | .09359503716721285 | 2.9794883231459846e-7 |
| .00125 | .09359526063164036 | 7.448440479673746e-8 |

Second-order convergence, max N mismatch 3.3306690738754696e-16. A/N=.779961125967043. No empirical evidence or absolute calibration. No new production code.

## Discrimination and next gate

Identical EOS and mu at fixed N give the same static TOV equations; preserving D a m_s preserves this sector irrespective of semantic labels. At identical full stress-energy and gravitational data GR does not respond to meaning separately. Independent gap spectroscopy, population and active-fraction measurement plus preparation energy accounting are required. Control meaning at fixed Hamiltonian/population, energy at fixed meaning, reversible preparation, and closed carrier+reservoir budget. An isolated system cannot gain mass through internal energy transfer alone. No independent semantic force, physical Quipu fit, full Kerr or stability proof is established. PNCS/PNV authority unchanged.

Background: Kittel and Kroemer, Thermal Physics, 2nd ed.; https://qm.qft.org/measurement-open-systems/detailed-balance/. Upstream IDT/RFC read-only; no changes.
