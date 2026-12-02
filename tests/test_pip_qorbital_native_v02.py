"""PNV execution tests; Python is only the existing CI observation harness."""
from copy import deepcopy
from random import Random
import pytest
from test_pip_native_e2e import pncs, execute, step

PROGRAM = "PIP_QORBITAL_CNOT_SECTOR_V0_2.pnv"
WITNESS = "PIP_QORBITAL_LINEAGE_WITNESS_V0_1.pnv"
CANDIDATE = "PIP_QORBITAL_SELECTED_CLUSTER_V0_1.pnv"
KEYS = ("a00", "a01", "a10", "a11")

def fixture(pncs):
    origin = execute(pncs, "PIP_HOTEL_SERIAL_ORIGIN_V0_2.pnv", {"now.object":"fixture"}).emitted
    now = step(pncs, origin, "selected")
    return {
        "hotel.selected_occurrence": now["NOW"],
        "hotel.orbital_address": ["relation", "path", "orbital", 0, 1, "fixture", "source"],
        "hotel.causal_index": now["INDEX"],
        "hotel.winding": now["WINDING"],
        "hotel.spinor_i_sign": now["SIGN"],
        "hotel.provenance": "synthetic-fixture",
        "paux.phase36_lift": [0.25*j for j in range(36)],
        "qorbital.control_address": 0,
        "qorbital.target_address": 5999999994,
        "qorbital.spectator_address": 0,
    }

def run(pncs, base, amplitudes):
    data = {**base, **dict(zip(("qorbital."+k for k in KEYS), amplitudes))}
    before = deepcopy(data)
    result = execute(pncs, PROGRAM, data)
    assert data == before
    assert result.receipt["effect_boundary"]["callbacks_invoked"] == []
    assert result.emitted["RESULT"][1] == base["paux.phase36_lift"]
    return result

@pytest.mark.parametrize("basis", range(4))
def test_exact_basis_and_inverse(pncs, basis):
    data = fixture(pncs)
    a = [[int(j==basis),0] for j in range(4)]
    result = run(pncs, data, a)
    expected = basis ^ (1 if basis & 2 else 0)
    assert result.emitted["AMPLITUDES"] == [[int(j==expected),0] for j in range(4)]
    assert run(pncs,data,result.emitted["AMPLITUDES"]).emitted["AMPLITUDES"] == a
    assert run(pncs,data,a).receipt == result.receipt

def test_full_two_room_12_qubit_permutation(pncs):
    # All 4096 amplitudes of two active six-qubit rooms, control bit 0 and target bit 6.
    # Input is a deterministic arbitrary complex vector, not a normalized phase encoding.
    # Spectator sectors are enumerated by the test driver; the gate runs in PNV.
    base = fixture(pncs)
    rng = Random(20261202)
    initial = [[rng.random(),rng.random()] for _ in range(4096)]
    expected = [None]*4096
    for i,a in enumerate(initial):
        expected[i ^ (64 if i & 1 else 0)] = a
    observed = [None]*4096
    restored = [None]*4096
    for spectator in range(4096):
        if spectator & 65:
            continue
        idx = [spectator, spectator|64, spectator|1, spectator|65]
        data = {**base,"qorbital.spectator_address":spectator}
        out = run(pncs,data,[initial[i] for i in idx]).emitted
        assert out["SECTOR"] == [0,5999999994,spectator]
        inv = run(pncs,data,out["AMPLITUDES"]).emitted
        for i,a,b in zip(idx,out["AMPLITUDES"],inv["AMPLITUDES"]):
            observed[i],restored[i] = a,b
    assert observed == expected
    assert restored == initial

def test_lineage_and_negative_controls(pncs):
    data = fixture(pncs)
    a = [[0,0],[0,1],[1,0],[0,0]]
    out = run(pncs,data,a).emitted
    witness = {**data,"qorbital.observed_lineage":out["LINEAGE"],"qorbital.observed_projection":out["AMPLITUDES"]}
    assert execute(pncs,WITNESS,witness).emitted["SAME"] is True
    corrupted = deepcopy(witness)
    corrupted["qorbital.observed_lineage"][3] += 1
    assert execute(pncs,WITNESS,corrupted).emitted["SAME"] is False
    changed = {**data,"hotel.winding":10**100,"hotel.causal_index":10**100}
    after = run(pncs,changed,a).emitted
    assert after["AMPLITUDES"] == out["AMPLITUDES"]
    assert after["LINEAGE"] != out["LINEAGE"]
    with pytest.raises(pncs.NativePNVAssertionError):
        run(pncs,{**data,"qorbital.target_address":0},a)
    with pytest.raises(pncs.NativePNVResolutionError):
        execute(pncs,CANDIDATE,{**data,"qorbital.selected_room_address_map":[],
            "qorbital.active_cluster_view":[],"qorbital.selected_operation":"CNOT"})
