# Hotel v0.3 — native fixed-graph backend binding

2026-12-11. This is a local execution candidate of the existing AVX2 executor, not a new interpreter, production registry admission, or complete Hotel runtime. Source authority remains the original PNV graph. No Python, JavaScript, host callbacks, new KAKU IDs, live AUX writes or replacement Hotel.

## Exact dependencies

- Original donor: owner Library archive PNCS_PNV36_TER12_Native_Codec_Research_v0_1.zip, extracted src/pnv_native.S SHA-256 63dc3eaab17c88c6160ca87bc116e997983d4c88db015193495e8c696a6794a9; Git blob computed locally db4813c64070a0c315d6490f95d0d599aa531fd1. Its original license/provenance remains applicable; not republished here.
- Graph: ../PIP_HOTEL_SIMULATION_V0_3.pnv, Git blob 8154a192eedc58603e2a1e53020d55f36a37fd02, SHA-256 b9fd8f0f9d57a05d2980da77757f2303a4530e7e93878ada9786e96a8a2b8a6e, parent 51b3c4f9a65cd34b99f92413faad61ec96c707fc.
- Backend addition: hotel_feedback_native.S, SHA-256 4d5bdcc070d574299bbc3fd12d2ddf5d8ca0193f2f88ae73ab12c8b3be7fda19; Git blob 36c9e8e7c650c10803007fa4e3a9e3e2486661e9.
- Linux x86-64, AVX2-capable CPU (feedback math scalar binary64; existing vector kernels unchanged), GNU-compatible assembler, cc, libc and libm, Bash/standard build utilities.
- Exact graph bytes are embedded by incbin and checked before execution. The native lowering is fixed to that graph, with four 32-step arms. This is not a general 402-node PNV interpreter. Build script verifies the pinned input hashes.

## Local resolved bindings

| PNV operator | Native implementation | Status |
|---|---|---|
| phase_history.active_projection | active x lane, fixture and first-step comparisons | LOCAL_EXECUTED |
| phase_history.history_projection | history y lane, fixture comparison and final value | LOCAL_EXECUTED |
| phase_history.baker | hf_baker | LOCAL_EXECUTED |
| phase_history.projective_kick | hf_kick; normalized projective action independently evaluated before and after each kick by hf_action | LOCAL_EXECUTED |

SOURCE binds six declared finite scalars. COMPOSITION lowers to typed argument registers; IDENTITY/ASSERT are native numeric/Boolean comparisons specialized to this graph; EMIT prints each final pair and graph assertion result. The original donor rejects the exact new graph with exit 23. The added command dispatch uses the existing backend, preserves the old argc=6 path, and executes only the exact pinned new graph. It does not implement general SOURCE/TRANSFORM/IDENTITY/COMPOSITION or dynamically resolve semantic occurrences. The local extension is not an admitted PNCS operator registry.

## Reproduction

Run bash build_hotel_feedback_native.sh /path/to/extracted/codec. The shell is a build and test harness, not the Hotel program. The actual computation is native assembly. For the legacy regression, rebuild the original donor and run its tests/test_native.sh against the extended binary copied to bin/pnv-avx2 and tests/test_codec.sh against the original codec.

Fixture: xA=xB=0.125, yA=0.125, yB=0.375, epsilon=0.25, eta=0.1. A0/B0 are controls; A1/B1 are coupled.

| arm | first x | final x | final y |
|---|---:|---:|---:|
| A0 | 0.25 | 0 | 9.6042640507221222e-10 |
| B0 | 0.25 | 0 | 1.0186340659856796e-09 |
| A1 | 0.24716546215307883 | 0.27292043231602858 | 0.20862525518168695 |
| B1 | 0.24908804618576333 | 0.28252489369286377 | 0.71849930108874105 |

96 distinct matched-state fixtures (8 active starts spanning both initial baker branches, 4 history values, 3 gains, epsilon=.25): 96/96 executions, 384/384 graph assertions, 12,288 transitions, local potential descent check per transition (tolerance 1e-14). Twelve negative tests pass with exit 23 (malformed inputs, wrong coupling domain, assertion mismatch, altered/truncated graph). Original executor 32/32 regression tests, original codec 23/23. These counts are not independent evidence of general runtime correctness. No CI result yet; no full PNCS compiler or canonical registry admission. The active phase-history state remains a binary64 projection; no exact long-horizon inverse, append-only storage or semantic recall benchmark is established by this simulation.

## Remaining owner dependencies — do not synthesize fake admission

The seven hotel-specific transforms in NAVIGATE and ACTION plus hotel.phase_history_state require real owner source resolution (see main binding ledger for all eight hotel.* names). The native serial ADVANCE v0.3 requires source-owned exact occurrence, winding, sign and realized observation and an executor supporting the full six-slot value composition. Existing serial v0.2 and IDT source provide the structure, not proof of native resident binding. The PNCS top-level program requires compiler/registered unit closure and runtime/occurrence admission. Keep these OPEN. Do not substitute the old RDSS_HILBERT_GUEST_REGISTER for the actual occupied occurrence chain. No live /dev/shm/ciel_noema was present. Native simulation PASS does not confer production authority.

See [execution receipt](HOTEL_NATIVE_FEEDBACK_RECEIPT_V0_1.json).
