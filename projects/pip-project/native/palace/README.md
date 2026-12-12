# PIP Hilbert Memory Palace — native 36D proposal bridge v0.1

Author research direction: Adrian Lipa. 2026-12-11. Local native conformance candidate, not production admission. One Hotel and one lineage; no duplicate guest register, Python or JavaScript runtime, new interpreter, or new operational authority.

## Source dependency closure

- Memory Ontology branch parent 3aac50f519c4a924ab3a8fbf6d31a07c4c5fbe5c: existing six-slot serial Hotel occurrence (parent, incoming, index, sign, theta_pi_units, object_ref), exact dyadic room genealogy distinct from occurrence.
- [RDSSG-Machine-Browser](https://github.com/AdrianLipa90/RDSSG-Machine-Browser/tree/ffe941ad4222ae211027acdf3827e15a3744bfda): existing native browser/Hotel/feedback dispatch; the new assembly includes browser_native.S unchanged. No fork of those files in this directory.
- [PNCS](https://github.com/AdrianLipa90/PhaseNav-Natural-Coding-System/tree/0322d440e6a2a311b1ebf0814e30d96651c93508): semantic source and existing program-unit registry. New graph is a fixed lowering, not a registry admission.
- [PNV-State-Memory](https://github.com/AdrianLipa90/PNV-State-Memory/tree/0330e77053f547725d93229619d11a118d887eb7): RECALL, WHY, WHAT_FOLLOWED, SUPER_CURRENT, VERIFIED_DESCENT and ADMIT; exact PAUX checkpoint identity distinct from 288-byte phase representation.
- [PNCore-BioOS](https://github.com/AdrianLipa90/PNCore-BioOS/tree/ca34f3746efdc35c04df551a70855d0d0419e7a4): owner persistence and native dispatch target.
- [TIR contextual geometry](../../../../formalism/tir-contextual-relational-geometry-v0.1.md) and [state-space ontology](../../../../formalism/memory-state-space-ontology-v0.1.md): source equal-amplitude 36-phase overlap, gradient and Fubini–Study tangent metric. Source semantic_bloch36.py blob 5dfe43e511085fdbc4b0c525a68da50d633a1a00. Do not use the legacy text-to-phase fallback or infer phase from room or identifier.

Original local owner archives required: PNCS_PNV36_TER12_Native_Codec_Research_v0_1.zip (donor assembly) and ZOSIA_NATIVE_SPATIAL_BROWSER_V2.zip (regression fixtures). Build script pins donor and dependency file hashes. No private archives or live data published.

## Mathematical and operational contract

For owner-supplied reference V and active unwrapped phase Q, z=(1/36) sum exp(i(Q_j-V_j)), R=|z|^2. A=-kappa ln((R+eps)/(1+eps)); normalization adds a constant at fixed eps to the original TIR action. kappa=ln(2)/(24*pi). The source gradient is grad_j=2*kappa Im(conj(z)*exp(i(Q_j-V_j)))/(36(R+eps)). It sums to zero. The equal-amplitude projective metric g=(I-11^T/36)/36 has rank 35; g^+=36(I-11^T/36). The candidate step Q'=Q-eta*36*grad is the inverse-FS gradient step on the zero-sum tangent. Original unwrapped phase is retained, no replacement of the 36D carrier by CP1. Common phase is not observable in R; full phase lift and exact occurrence references remain separate.

For fixed V, ||grad R||<=2/sqrt(36) and ||Hess R||<=4/36 by differentiating the complex mean and applying Cauchy–Schwarz. Consequently 36||Hess A||<=4*kappa*(1/eps+1/eps^2). Use eta>=0, eps>0 and eta*4*kappa*(1/eps+1/eps^2)<1 for nonzero eta. This sufficient local-step domain and tolerance are mathematical/numerical choices, not a new production gate. In exact arithmetic the descent lemma guarantees non-increase of A during that step. R=0 can be stationary, so this is not general navigation, consolidation, or exploration. No global coupled time-evolution, physical force or arbitrary 36D Baker lift claimed. Existing CP1 baker-feedback remains separately supported.

Graph PIP_HILBERT_PALACE_36D_V0_1.pnv composes selected occupied occurrence, room projection, exact prefix metric, full overlap, projective memory step and read-only result. Local lowerings implement those operations in the fixed graph; source-owned registry and real PAUX identity verification remain OPEN. RDSSG field, serial advance, previous occurrence cycle and legacy codec share the same executable dispatch, but the V2 geometric triplets are not silently treated as PAUX phase lanes. No semantic RDSSG-to-PAUX binding claimed.

## Fixture ABI — not production transport

Little-endian 56+352*N bytes, 1..256 serial rows. Header: count, NOW index, recall target (u64), eta and eps (binary64), next object token and observation token (u64, unused here). Row: parent, incoming (signed 64-bit, -1 absent at origin), index (u64), sign (i64), theta_pi_units, object token, depth, k (u64), 36 unwrapped binary64 phase values in radians (288 bytes). Same bounded genealogy as v0.4 (depth 0..62); phase magnitude <=1e6 for local numeric fixture. NOW=N-1, target occupied, parent/incoming/index/sign/theta validated. Numeric tokens are synthetic, not registered KAKU or radical IDs. Input is not a verified PAUX checkpoint or complete PNLF descriptor. No phase reconstruction from metadata. Local code never writes input. Output reports exact room and prefix readouts, overlap, A, next A/R, and all 36 proposed lanes as diagnostic text (not a new production wire format). No mutation, ADMIT, persistence or next occurrence performed by this command.

## Reproduction

From this directory:
    bash build_palace.sh <browser checkout or extracted v0.1> <extracted codec> <extracted V2>
Requires Linux x86-64 AVX2, GNU assembler/cc/objcopy, libc/libm, make, Bash, awk, jq, core utilities. Build/test scratch directory is removed on exit. Assembly is the native kernel; shell/awk are only test/build harness. All graph bytes checked against embedded source. All new source and tests below are pinned; rebuild tested 2026-12-11.

113 fixtures: 16 deterministic seeds x two recalled occurrences x three gains (96), 16 common componentwise rephasings, one NOW recall. 4,068 lane comparisons to independent scalar formula, tolerance 2e-13, and zero-sum displacement check. 16 matched interventions (eta=0 control equality and eta=.1 distinct proposals), 16 shared coordinate transformations, 12 rejected malformed cases. Input unchanged for the 96 base cases. Native descent check tolerance 1e-14. All previous suites rerun in the same executable: browser 18 field checks/8 negative, Hotel 128 room/prefix cases/5 causal-replay/2 advance/16 negative, feedback 96 fixtures/384 assertions/12,288 transitions/12 negative, legacy 32/32 and codec 23/23. No full CI or native host deployment result.

Example for same NOW=4 and object token 101: occurrence 0 has R=.86584443443691106, next R=.86622700123767327, A=.0010437175590711299, next A=.0010405662315955927; occurrence 2 has R=.92626226102975362, next R=.92647564139179428, A=.00055895929235092476, next A=.00055729175626030515. These are synthetic evidence, not real semantic memories.

## Remaining integration

Bind actual registered KAKU/RADICAL and PNCS program units, source owner checkpoint plus occurrence provenance, actual native PNAML/PAUX/PNStore and resident query/ADMIT. Existing owner must commit realized events with actual source evidence; proposals and recall must never be appended as facts automatically. Provide Kepler–Collatz typed transitions, transport/holonomy and adaptive geometry through existing source operators. Validate restart, multi-event closed loop, real semantic recall, benchmarks against controls. Do not promote this finite local graph to a full program of the Palace or to canonical NOEMA. No license, CI or other repositories changed.

## Isolated PNStore persistence witness

[Native fixture adapter, pinned build and evidence](store/README.md). Existing PNStore media core persists and recovers exact synthetic Palace rows, with identical proposal replay after process reopen. Production PAUX authentication, resident ADMIT and restart remain open.

## Native path and holonomy witness

[Path source, build and evidence](path/README.md). Native retained shortened Collatz history and 36D Bargmann loop measurement, with exact recomputation after PNStore fixture restore. No causal identification between the two readouts or full Kepler orbital binding. No Python/JS runtime.

## Kepler orbital proposal — fixed 18+18 sector

[Native orbital source and conformance](orbit/README.md). Same-process 36D proposal -> exact declared sector -> FS displacement -> fixture event kick -> Kepler Verlet. Synthetic event flag only, no endogenous return or production admission.
