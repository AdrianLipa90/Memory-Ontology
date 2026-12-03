# MEFE v0.7 — topological memory, holonomy and curvature coupling

2026-12-03. Candidate extension of [v0.6](rdss-memory-einstein-field-equations-v0.6.md) and ISO-57. No change to core law, IDT/RFC authority or PNCS/PNV runtime.

## Exact graph and spectral sector
On a connected oriented graph, edge phases u_e in U(1) define cycle character W_z=product u_e^(z_e). Vertex gauge cancels on cycles. Spanning tree gauge gives U(1)^E/U(1)^V ≅ Hom(H_1(G,Z),U(1)) ≅ U(1)^(E−V+1). A flat connection can have nontrivial holonomy on noncontractible cycles. Local Maxwell stress vanishes for F=0; a constant coefficient integral F wedge F is metric independent. Holonomy alone does not guarantee gravitational stress or recover a unique history.
For N≥3 ring nodes, u_j=exp(i theta/N), L=2I−U−U† has eigenvalues 2−2 cos((2πk−theta)/N). H=E_hop L yields carrier energy depending on holonomy, not a separate semantic mass. Gauge conjugation preserves spectrum. E_hop and operational history retention need independent specification.

## Candidate scalar–Gauss–Bonnet branch
Introduce local compact scalar theta(x) modulo 2π, which could represent a Wilson-line modulus on a fixed internal cycle only given an explicit reduction. Not an arbitrary spacetime loop promoted to a local scalar. In geometric units,
S=(16π)^−1 integral sqrt(−g)[R−2Λ0−k(∇theta)^2+λ_GB f(theta) G_GB] d^4x,
k>0, λ_GB length squared, f=sin(theta), G_GB=Riemann²−4Ricci²+R². This is a new constitutive choice within known scalar–GB gravity, not a derivation from RDSS.
Define H_mu_nu[f] as the metric Euler derivative of integral sqrt(−g) f G_GB divided by sqrt(−g), with inverse metric variation. Equations:
G_mu_nu+Λ0 g_mu_nu+λ_GB H_mu_nu=k(∂_mu theta ∂_nu theta−g_mu_nu (∇theta)^2/2),
2k Box theta+λ_GB f'(theta) G_GB=0.
Diffeomorphism identity ∇^mu H_mu_nu=−G_GB ∂_nu f/2 gives Bianchi consistency on shell. Constant f has no local metric variation in 4D. No full stability/hyperbolicity result.

## Schwarzschild decoupling limit
Λ0=0, F=1−2M/r, G_GB=48M²/r⁶, epsilon=λ_GB/(k M²). Regular horizon, constant asymptotic theta_inf. (r² F theta')'=−24 λ_GB M² cos(theta)/(k r⁴). Linearization yields
theta=theta_inf+(λ_GB cos(theta_inf)/(kM))(1/r+M/r²+4M²/(3r³))+O(epsilon²).
Q_theta/M=epsilon cos(theta_inf)+O(epsilon²), theta_H−theta_inf=(11/12) epsilon cos(theta_inf)+O(epsilon²).
Metric backreaction begins at second order for fixed k, not computed here. Q is not independent history hair at fixed boundary conditions. Constant theta with f'=0 is a solution, stability open. No full Kerr or metric solution.

## Executed local diagnostic
Python NumPy/SciPy, not native or physical. Ring N=12 theta=1.2: holonomy gauge error 7.021666937153402e−16, gauge spectral error 1.1102230246251565e−15, analytic spectrum error 1.9984014443252818e−15, minimum eigenvalue .009991669443947665 vs zero to machine precision for theta=0.
Nonlinear scalar on fixed Schwarzschild: x=2M/r, ((1−x) theta_x)'=−1.5 epsilon x² cos(theta), theta(0)=.4, theta_x(1)=1.5 epsilon cos(theta_H). Brent horizon shooting, DOP853 rtol 2e−12 atol 2e−14, start x=1−1e−6 second-order series, max step .025. 1001 samples plus horizon.
| epsilon | Q/M numerical | Q/M linear | max profile error |
|---|---:|---:|---:|
| .1 | .0898333322774 | .0921060994003 | .00249910328460 |
| .05 | .0454954001121 | .0460530497001 | .000611073023061 |
| .025 | .0228885812687 | .0230265248501 | .000150868383367 |
| .0125 | .0114789697157 | .0115132624250 | .000037467769723 |
Error decreases approximately quadratically in coupling; max asymptotic boundary error 2.22e−16. Ablation epsilon=0 gives exactly constant phase, theta_inf=π/2 at epsilon=.1 gives constant to 2.22e−16. These are mathematical diagnostics, not a measured gravitational effect.

Next gate: derive compact scalar from physical carrier, independently calibrate coupling, compute second-order metric and compare existing observational constraints; test history intervention with identical boundary data. No empirical or cosmological prediction calibrated, no proof of mentalism, no native execution.

External context: https://doi.org/10.1103/PhysRevD.105.124031 ; https://doi.org/10.1103/PhysRevD.110.024033 .