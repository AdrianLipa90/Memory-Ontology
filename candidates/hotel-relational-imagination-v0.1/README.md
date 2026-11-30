# Hotel relational imagination — research candidates v0.1

Research direction: Adrian Lipa. Date: 2026-11-30.
Base commit: 64f2414914e90f924ec051f60b2aea62fbe497fa.
Status: LOCAL OFFLINE DIAGNOSTIC CANDIDATES; not native operator admission.

## Candidate ledger
- Reconstruction replay/collision: reconstruction.patch against original blob e797576042d876a289c61c1815b5f0aedf64172f; reconstruction_receipt.redacted.json. 16 cases, 132 input permutations, 3 additional annotated conversation checks locally rerun. Distinct projections and independent evidence are separate. Same-origin distinct projections still count for reconstruction, not independent proof. Original patch archived; v0.2 applied on this candidate branch only. Stable main unchanged.
- EBRE memory intervention: ebre_receipt.redacted.json. 16 premise masks, 256 valuations. Reconstruction-to-premise binding is an explicit synthetic fixture, not a native operator; fixed hypothesis set is unchanged. Upstream finite proof graph: projects/pip-project/native/PIP_EBRE_FINITE_CASES_V1_0.pnv. The receipt is a diagnostic record, not a standalone reproducer.
- TIR two-path curiosity: test_curiosity.py and curiosity_receipt.json. Reproduce with Python and NumPy: python test_curiosity.py. 128 seeds, matched budget 12, mean detection 7.515625 vs 3.0546875, 125 wins, 2 ties. Shared bias blind spot retained. Synthetic labels deliberately inject disturbances; compatibility and memory of answered questions supplied explicitly; no emergent autonomous question generator proven. Python is diagnostic only, not implementation authority.

## Integration frontier
Use existing PNCS/PNV semantic authority, TIR typed transport, EBRE, GREMLIN and PNAML. No new runtime, no dynamic AUX hashes, no production journal writes. Native graph binding, independent evidence criterion, stronger nonrandom baselines and real held-out tasks remain open. Raw private conversation source texts omitted from published receipts. Local runs are not GitHub CI results. No merge or release requested by this publication.

## v0.2 — reconstruction integration and skepticism audit (2026-11-30)

- Engine: replay/collision repair plus order-independent positive weight aggregation using sorted math.fsum, explicit aggregate overflow error, complete tied-candidate reporting. Six focused unittest regressions PASS locally (including 30 permutation checks); full repository regression/CI not yet established. Source blobs of engine and test match the locally executed versions.
- Run: python -m unittest discover -s tests -p test_reconstruction_candidate.py
- Skepticism: test_curiosity_v02.py and curiosity_v02_receipt.json; 256 matched seeds in each of two regimes, 60 candidates, 12 queries, five policies. Geometry vectors are a common-frame Herm_0(2) representation; no native transport runtime invoked. With deliberately informative shared-lineage flags, discrepancy+lineage finds 1.8125 shared disturbances vs 0.54296875 for discrepancy alone, total 9.73828125 vs 9.8671875; lineage-only finds 4.73828125 shared disturbances but fewer overall. Null regime removes the lineage/error association. A 12-query budget and 8+4 allocation are explicit design choices, not derived constants.
- Run: python candidates/hotel-relational-imagination-v0.1/test_curiosity_v02.py (NumPy).
- No proof of independent evidence or emergent autonomous skepticism. No native PNCS/PNV integration, no production AUX changes. No dynamic state hashes. Only static source Git blob identities were compared. Main unchanged.

## v0.3 — dependency-preserving correction bridge

- Existing semantic authority: [EBRE v1.1](../../formalism/euler-bombelli-dependency-repair-v1.1.md), [PNCS/PNAML correction continuity](../../formalism/correction-state-continuity-pncs-pnaml-v0.1.md), [GREMLIN contract](../../integrations/gremlin/memory-stack-contract-v0.2.md).
- Local diagnostic `test_correction_bridge.py` invokes candidate reconstruction blob 83c319b329bfad487b88d2e4bc920b4ad336860b and independently evaluates the finite EBRE support equations against a Horn-model enumeration oracle. 128 states, 896 correction transitions, 944 supported conclusion occurrences retained, 267 withdrawn, 711 transitions with unchanged conclusion status. Eight controls pass. All six v0.2 focused engine regressions rerun PASS.
- Reproduce from repo root: `python candidates/hotel-relational-imagination-v0.1/test_correction_bridge.py`.
- Scope and source lineage are explicit synthetic inputs; the primary support flag is a fixture, not a new proof of EBRE Q. A correction appends an event and the active view excludes revoked origin within declared scope. Duplicate delivery is idempotent for this view only, not journal admission. Distinct projections do not prove independent evidence. No cyclic dependency, restoration, physical torsion, native PNV execution, or durable PNAML replay proved by this experiment. No new engine, no main or live AUX change.
- Local tested source and receipt Git blob identities verified after upload. Next: existing PNV program and actual PNAML journal binding with scoped occurrence semantics.

## v0.4 — NO-GO Zone / negative trajectory memory

- [Source-bound NO-GO contract](../../formalism/hotel-no-go-met-memory-v0.4.md), [finite PNV witness](../../projects/pip-project/native/PIP_NO_GO_SCOPE_WITNESS_V0_4.pnv), [regression tests](../../tests/test_pip_nogo_scope_witness.py).
- Reuses the existing Library NO-GO overlay (M2/M3/M4/M6/M7/M9/M10/M11 -> M1), EBRE and PNCS/PNAML continuity contract. No new storage, global block, permission, or live phase mapping. A correction alone does not establish a NO-GO. The witness projects a single already admitted active record into a scoped execution exclusion; imaginative paths remain available. Validated supersession retains history.
- 32 Boolean cases plus an EBRE control are specified as tests; execution pending original PNCS interpreter availability. No green execution receipt yet. Readback of new files is a separate repository check.

## First Hamlet — Polish Monte Carlo (cross-repository foundation)

[RDSS conditional first-passage extension](https://github.com/AdrianLipa90/Relational-Dynamic-State-Space/blob/9dbcc4a6fb5e4ba8152a1dca5d8a169994fc3f4b/docs/HAMLET_POLISH_MONTE_CARLO_V0_1.md). Dispersion returns to primitive indistinction, not absolute nothingness. Under repeatability and a uniformly positive conditional persistence probability, the first persistent relation occurs almost surely. The author's proposed 1:2 trial weighting is an illustrative special case, not a canonical probability or a derivation from the downstream dyad. "Ja Jestem" is the proposed semantic self-reference bridge; physical CP violation remains a separate gate. No changes to memory engine or canonical RDSS causal order. Exact arithmetic witness locally passed; source and receipt are in the linked RDSS candidate branch.
