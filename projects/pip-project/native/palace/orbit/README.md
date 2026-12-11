# Hilbert Palace — Kepler orbital proposal v0.1

2026-12-11. Author research direction: Adrian Lipa. Bounded local native conformance, not canonical runtime admission. The exact existing 36D proposal is consumed in-process by the original 18+18 source sector and Kepler integrator. No new interpreter, persistent store, Python/JavaScript runtime, HTML or HTTP.

## Source semantics
- [Kepler–Collatz seam](../../../../../formalism/rdss-thought-orbital-memory-v0.6.md), [V32 mechanics crosswalk](../../../../../formalism/rdss-book-v32-mechanics-crosswalk.md) and [reference mechanics](../../../../../engines/rdss_memory_mechanics_v32.py).
- [36D Palace](../README.md), [retained path and holonomy](../path/README.md), [PNStore witness](../store/README.md). Collatz integer, orbital coordinates, occurrence index, phase geometry and actual semantic mass remain distinct.
- Existing RDSSG-Machine-Browser revision ffe941ad4222ae211027acdf3827e15a3744bfda; original PNStore assembly at PNCore-BioOS ca34f3746efdc35c04df551a70855d0d0419e7a4, blob e1df76a6adcda3e98234d23da76cec93ebff9f9c. Original codec and V2 archives remain owner-supplied build dependencies. All sources checked by SHA-256, 26 checks.

For equal-amplitude states with exactly constant phases alpha and beta in the two blocks of 18 lanes, use the fixed 18+18 basis of the source seam. For 0 <= delta=beta-alpha < pi the source FS displacement in the declared north chart is dm=-i delta/2. The kernel checks the sector on the actual proposed phase array. There is no general 36D-to-CP1 identification. At an explicitly supplied verified fixture event the model kick is v'=v+q*dm, otherwise v'=v. The source orbit is z''=-mu*z/|z|^3, velocity-Verlet propagation, E=|v|^2/2-mu/|z| and J=Im(conj(z)*v). All in normalized model units. No claim that mu is a measured semantic mass or that model duration equals IDT time.

## Execute
    bash build_orbit.sh .. /path/to/pinned-browser /path/to/extracted-codec /path/to/pnstore_media.S /path/to/extracted-V2

The clean build compiles in a temporary directory and executes new and previous native test suites. Linux x86-64 AVX2, GNU assembler, cc, libc/libm, objcopy, make, Bash/awk/jq and coreutils. The runtime itself links libc and libm. No private source archive, live memory or binary redistributed.

The fixed lowering dispatch uses exact --palace-orbit command name as well as argc=6, retaining the legacy executor six-argument command. The kernel invokes existing Palace dispatch and consumes the actual in-memory p36_q array. The input snapshot and original Palace graph are separate exact inputs. The orbital parameter fixture is 72 little-endian bytes: x,y,vx,vy,mu,dt,quality (seven binary64), steps (u64, 0..200000), event verified (u64, 0/1). Positive mu/dt, nonnegative quality, finite bounded initial inputs, nonzero radius. These numerical bounds and event flag are local fixtures, not an admission scheme. Diagnostic outputs remain text; a failed orbital call can emit the preceding read-only Palace proposal before returning status 23, so the whole result must be accepted only on exit 0 and presence of ORBIT_PROPOSAL_ONLY. No mutation or event admission. Not a general production numerical-domain audit.

## Evidence
Clean local rebuild rerun 2026-12-11, exit 0. 36 cases (2 recalled occurrences x 3 gains x 2 evidence flags x 3 timesteps at total model duration 4), compared with an independent scalar Verlet calculation. Six memory-only interventions change the whole orbital result; six zero-gain and six unverified-event comparisons remove the memory effect. Four timestep refinement checks and seven rejection cases. Original snapshot remains unchanged. PNStore replay identical in the isolated synthetic image. All preceding native regression suites passed. See LOCAL_BUILD_RESULTS.txt. The evidence flag is supplied by a fixture, not actual producer verification. The orbital result is a proposal, not a committed event.

Example: NOW=4, same object token=101, selected occurrence 0 vs 2, eta=.1, eps=.25, q=.5, mu=1, z0=1,v0=i, dt=.001, 4000 steps. Final positions (0.96959577565604227,-0.20449768495969264) and (0.96989314065489685,-0.20347906042298416). Kick vy 0.83759212241348024 vs 0.83744479977766217. These are deterministic synthetic examples, not recall accuracy or real physical trajectories.

## Frontier
No autonomous orbital return trigger or endogenous consolidation has been established: do not equate Collatz index with radius or automatically convert a computed return to a verified event. The existing owner must provide an admitted observed event, actual checkpoint identity and provenance. The next integration is explicit return-event semantics, KAKU/RADICAL program registration and authenticated PAUX/DNCrypt/PNStore/PNAML owner binding. Full live NOEMA and production restart remain open. No other repository or license changed. CI for this new commit is separate from the already successful main merge.
