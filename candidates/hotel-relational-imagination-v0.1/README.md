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
