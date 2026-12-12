# REVIEW — evidence-sensitive reconsideration v0.1

Research direction: Adrian Lipa, 2026-12-12. Proposed Memory-Ontology operator contract; source implementation in the existing native PNStore agent-lab, not admission to live NOEMA.

RECALL -> REVIEW -> GUIDE -> observed EVENT -> TRACE -> retained PATH. REVIEW reads the existing admitted, scoped history; it must not create an event or change weights. Clues (changed conditions, staleness, conflict) are hypotheses about applicability, not outcome receipts. No clue: KEEP_GUIDE. Clue plus previously failed alternate and caller-declared safe diagnostic: PROPOSE_PROBE. Same clue without a safe diagnostic: HOLD_PROBE. A proposal is not execution permission. Actual owner admission, scope, evidence dependencies, and ordinary authorization remain unchanged. Unknown is not a safe classification. An unconfirmed clue never changes the learned route. Only observed outcomes can enter TRACE through the existing admitted event path. Preserve original occurrence identities; no global prohibition or erasure. An actual failed probe can be retained as an observation, but the false-clue control intentionally leaves the medium unchanged to isolate proposal semantics.

Finite native witness: score = successes minus failures per operation and route; GUIDE uses the same integer ranking and lexical tie-break, with weight = 0.1*score. This avoids floating-point tie drift. A past failure can therefore be reconsidered without erasing it. A clue on an unrelated operation cannot trigger this correction. The caller supplies the clue and safety label; this version neither discovers clues nor authenticates the labels nor dispatches a probe. The parity test uses synthetic records only, not real experience. Repeated probes, automatic context detection, budgets, authenticated owner admission and live integration remain open. No new storage engine, interpreter, dynamic AUX hash or model weight change.

Reproduction with exact owner-supplied PNAML Mobile 1.5.18 archive (SHA-256 649654ee105d4d59019dcf3318ba03d8bcc10b267a68d8826b27ac8c66c6b1de) and original PNStore source (SHA-256 5dd000bae23a111d3d396a0d78f668707be6a5b3e4e0f18cbb20d0666b384e4a):

    cd projects/pip-project/native/palace/agent-lab
    bash build.sh /path/to/pnstore_media.S
    bash experiment.sh /path/to/PNAML_Mobile_1_5_18_native_execution_bundle.zip
    bash test_review.sh /path/to/PNAML_Mobile_1_5_18_native_execution_bundle.zip

Local execution 2026-12-12: original regression EMPIRICAL=PASS; REVIEW=PASS CLUE_ONLY_NO_WRITE=PASS UNSAFE_HOLD=PASS SCOPE=PASS FALSE_CLUE=PASS RECOVERY=PASS RESTART=PASS TIE_PARITY=PASS. Real route failure in an isolated package copy and two real successful executions after restoration; all review commands read-only. Tested source Git blobs agent_memory.c 98d5086b0b76db46ce78d736db057af3bef0b123 and test_review.sh 7e2d4f4ed14bbbed4b61b69ec15a09c751712471. Local fixture only, no cross-chat state, live AUX or autonomous discovery claim. See existing [correction continuity](correction-state-continuity-pncs-pnaml-v0.1.md).
