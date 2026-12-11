# Hilbert Palace — native retained path and holonomy v0.1

2026-12-11. Local fixed-graph conformance. Native PNV source and x86-64 assembly (existing AVX2 dispatch). No Python, JavaScript, Node, browser, or HTTP runtime. Build/test tools are Bash, GNU assembler, cc, awk, jq and standard utilities; the path executable links only libc/libm and the OS loader. GitHub API automation is not a runtime dependency.

## Source semantics and boundaries

- [V32 memory mechanics](../../../../../engines/rdss_memory_mechanics_v32.py) and [Kepler–Collatz seam](../../../../../formalism/rdss-thought-orbital-memory-v0.6.md): shortened positive integer Collatz map C(n)=n/2 for even n, (3n+1)/2 for odd n. Preserve parity and odd intermediate 3n+1, revalidate reverse step. Distinct from accelerated odd valuation map and unaccelerated parity-phase itinerary. No global convergence claim.
- [Orbital ternary memory](../../../../../formalism/orbital-ternary-memory-algebra-v0.3.md): orientation, integer multiplicity and raw history are distinct from reduced path readout. Here the numerical phase is the normalized Bargmann product of the existing 36D equal-amplitude overlap operator, not a general SU(2) Wilson transport or a complete winding-chain implementation.
- [36D Palace](../README.md) and [PNStore conformance](../store/README.md): reuse existing snapshot, overlap and media fixture. No second memory store.

Path graph PIP_HILBERT_PALACE_PATH_V0_1.pnv reads the contiguous serial occurrence sequence from a selected start to NOW and explicitly closes it for the geometric measurement. The closure edge is a mathematical comparison, not an observed historical event. Reverse orientation is a query, not deletion or reversal of execution time. Multiply normalized adjacent complex overlaps, including closure; phase is arg of product. Near-zero overlap (absolute value below 1e-12) makes this numerical chart undefined. Both endpoints and ordered edge references are emitted; holonomy does not uniquely encode history.

The exact shortened Collatz history is generated for a separately supplied positive integer and finite horizon, not inferred from room, phase or object identity. Each record contains source, parity, odd intermediate (0 for even), target. Reverse validates each step and returns the seed. This is a bounded reversible arithmetic witness; no automatic consolidation of real memories, endogenous Kepler return, or causal coupling between Collatz and phase is established. The source orbital velocity-Verlet sector remains to be bound. Prime-code materialization and general signed path groupoid are separate.

## Fixture and build

Append 24 bytes to the existing Palace snapshot: unsigned 64-bit seed, unsigned 64-bit horizon 0..64, signed orientation +1/-1. At least three selected occurrences, maximum 256 total. Existing finite phase and genealogy ABI retained; reject odd intermediate overflow in uint64. These are fixture bounds, not ontology limits or new production rules. Output is diagnostic, read-only. No actual storage of derived Collatz history or Berry result: replay recomputes both from the original restored rows and same query suffix.

    bash build_path.sh .. /path/to/pinned-browser /path/to/extracted-codec /path/to/pnstore_media.S /path/to/extracted-V2

All 22 source checksum checks passed in a clean build. Dependencies pinned to parent 9771aa8a3a89d2e6ea272812989997f737be49db, RDSSG-Machine-Browser ffe941ad4222ae211027acdf3827e15a3744bfda and PNCore-BioOS ca34f3746efdc35c04df551a70855d0d0419e7a4 (original PNStore blob e1df76a6adcda3e98234d23da76cec93ebff9f9c). Private archives remain external, no new license or CI changes.

## Evidence

72 loop checks (24 seeds, forward/reverse and rephased), all 24 base phases nonzero at declared threshold; 24 reversal and 24 common frame/per-state phase invariance checks. 304 counted shortened Collatz history tests (48 orientation runs +256 seed/horizon combinations), 9667 counted steps; additional collision, max-even uint64 and restored replay checks. Eleven expected rejections. PNStore restored identical original query bytes and full output. All earlier Palace, PNStore, browser, occurrence, feedback, executor and codec suites passed in the same clean build. See LOCAL_BUILD_RESULTS.txt and LOCAL_RECEIPT_V0_1.json. No CI, real PAUX identity/admission, live PNAML, full Kepler dynamics or autonomous Palace claim.
