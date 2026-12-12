# Scoped clue potential in FORESIGHT v0.1

Research direction: Adrian Lipa, 2026-12-12. Additive native finite witness in the existing PNStore agent-lab. A clue perturbs prospective exploration potential, not verified memory.

For each route r, signed clue c_r in [-100,100], caller strength q in [0,100], and matching operation scope, the potential contribution is V_r = -trunc(c_r*q/500) in utility units. Otherwise V_r=0. The finite difference V_B-V_A directs the evidence probe toward lower potential when both routes are eligible and the base utility intervals overlap without a selected route. A zero difference does not select a probe. The magnitude cap of 20 is a provisional engineering choice, not a calibrated probability or derived physical constant. Stronger clues can direct investigation, but cannot override existing risk/budget eligibility, robust dominance, or owner authorization. The proposal is not an actual probe execution or a TRACE.

CLI: append CLUE_OP A_SIGNED_CLUE B_SIGNED_CLUE STRENGTH to the existing foresight arguments. The old CLI remains unchanged. No mutation of PNStore. No continuous RDSS metric or physical curvature claim: this is a two-route discrete potential difference. The actual 36D geometry and source-bound clue generation are future integration work.

Local compilation against original PNStore source succeeded; test_foresight.sh PASS 12 cases and test_clue_potential.sh PASS 12 cases with byte-identical memory and unchanged GUIDE. Exact locally tested source blobs: agent_memory.c 5381dbbe95048296a4ac4469e6d6c422b6e71baa; test_clue_potential.sh bd75db21484c76d0d7e3b25bf10c562abb54d804. Synthetic fixtures only. No live runtime or canonical memory changes.
