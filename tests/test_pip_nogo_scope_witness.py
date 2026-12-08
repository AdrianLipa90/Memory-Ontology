"""Finite NO-GO binding regression against the existing PNCS interpreter.

Uses already validated/superseded flags as explicit static inputs, not an
admission or a durable journal implementation.
"""
from itertools import product
from copy import deepcopy
from test_pip_native_e2e import pncs, execute
from test_pip_ebre_dependency_repair import state, repair, FULL, REVISED

PROGRAM = "PIP_NO_GO_SCOPE_WITNESS_V0_4.pnv"


def source(active=True, superseded=False, scope=True, pattern=True, execution=True):
    return {
        "record.ref": "fixture:ng:1",
        "record.active_validated": active,
        "record.superseded": superseded,
        "record.supersession_ref": "fixture:sup:1" if superseded else None,
        "record.scope": "context:A",
        "record.pattern": "mechanism:A",
        "query.ref": "fixture:query:1",
        "query.scope": "context:A" if scope else "context:B",
        "query.pattern": "mechanism:A" if pattern else "mechanism:B",
        "query.execution": execution,
    }


def test_exhaustive_scope_and_execution(pncs):
    for active, superseded, scope, pattern, execution in product((False, True), repeat=5):
        s = source(active, superseded, scope, pattern, execution)
        prior = deepcopy(s)
        result = execute(pncs, PROGRAM, s)
        applies = active and not superseded and scope and pattern
        assert result.emitted["MATCH"] is applies
        assert result.emitted["EXCLUDE_EXECUTION"] is (applies and execution)
        assert result.emitted["RECORD"] == [
            s["record.ref"], s["record.supersession_ref"], s["query.ref"],
            scope, pattern, applies, applies and execution]
        assert s == prior
        assert not result.receipt["effect_boundary"]["external_effects"]


def test_correction_is_not_automatic_no_go(pncs):
    # Original EBRE has lost every support. That is not evidence of a
    # forbidden action pattern, much less an admitted NO-GO record.
    flags = (False, False, True, False, False, True)
    before = state(pncs, FULL, flags, "before")
    after = state(pncs, REVISED, flags, "after")
    result = repair(pncs, before, after)
    assert result["A_STATUS"] == [False, False, False]
    assert execute(pncs, PROGRAM, source(active=False)).emitted["MATCH"] is False
    # Independently admitted fixture: retain imagination; exclude matching
    # execution only; a superseding event restores the absence of exclusion.
    assert execute(pncs, PROGRAM, source(execution=False)).emitted["EXCLUDE_EXECUTION"] is False
    assert execute(pncs, PROGRAM, source()).emitted["EXCLUDE_EXECUTION"] is True
    assert execute(pncs, PROGRAM, source(superseded=True)).emitted["EXCLUDE_EXECUTION"] is False
