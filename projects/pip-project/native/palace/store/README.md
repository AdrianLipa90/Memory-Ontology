# Hilbert Palace — isolated PNStore persistence witness v0.1

2026-12-11. Author research direction: Adrian Lipa. Scope: local host-process conformance of existing PNStore media core with the Palace's synthetic 36D occurrence rows. No canonical admission, DNCrypt/PAUX authentication, live NOEMA access, production persistence or new storage engine. The test adapter is not a semantic authority or a new production wire format. No Python or JavaScript runtime.

## Pinned dependencies

- [PNCore-BioOS original PNStore media assembly](https://github.com/AdrianLipa90/PNCore-BioOS/blob/ca34f3746efdc35c04df551a70855d0d0419e7a4/arch/x86_64/pncore/pnstore_media.S), Git blob e1df76a6adcda3e98234d23da76cec93ebff9f9c, SHA-256 5dd000bae23a111d3d396a0d78f668707be6a5b3e4e0f18cbb20d0666b384e4a. Unchanged; supply this file at build time.
- [PNStore media specification](https://github.com/AdrianLipa90/PNCore-BioOS/blob/ca34f3746efdc35c04df551a70855d0d0419e7a4/spec/PNSTORE_MEDIA_REALIZATION_V0_1.md): 64 KiB medium, 15 immutable 4 KiB generation extents, alternating HEAD slots, prepared/published split and external durable barriers.
- [Existing PNV State Memory / PAUX / DNCrypt / PNStore convergence](https://github.com/AdrianLipa90/PNCore-BioOS/blob/ca34f3746efdc35c04df551a70855d0d0419e7a4/spec/PNV_STATE_MEMORY_PAUX_DNCRYPT_PNSTORE_V0_2.md): production integration target. Logical checkpoint identity and authenticated reconstruction metadata are not replaced by our raw fixture.
- Palace source parent 9a1476ba3efe169709665322ffae17881625fb2c, ../PIP_HILBERT_PALACE_36D_V0_1.pnv and existing kernel.
- [RDSSG-Machine-Browser pinned backend](https://github.com/AdrianLipa90/RDSSG-Machine-Browser/tree/ffe941ad4222ae211027acdf3827e15a3744bfda).
- Original owner codec archive PNCS_PNV36_TER12_Native_Codec_Research_v0_1.zip, extracted src/pnv_native.S. Build script pins every compiled source. No private archive distributed.

## Exact local integration

palace_store_fixture.S is a host test adapter around the unchanged PNStore functions. It creates only a new isolated test image (O_EXCL), uses locking, pwrite64 and fsync of the prepared extent before publishing HEAD and fsync again, and restores a validated prefix of committed rows. It checks row length, serial parent/index/incoming, spinor sign, theta, exact dyadic room bounds, nonzero object token and finite phases. The fixture row is exactly the existing Palace row: 64 bytes of occurrence and room metadata followed by 288 bytes of float64-le phases. The first 64 bytes are not a canonical PNCS/PAUX descriptor. Deterministic generation tokens in the PNStore transition-ID and object-digest slots are synthetic, not authenticated identities. CRC32C checks accidental corruption, not adversarial authenticity. The fixture does not implement admission, DNCrypt or arbitrary-precision genealogy. The test harness supplies temporary regular files only; do not run the adapter against real devices, stores or live state.

The test exercises independent processes for each append/restore, builds a Palace query from restored rows using the existing ABI and compares the entire output byte-for-byte. Recall remains read-only. A separately supplied synthetic realized event extends the lineage, not an automatically promoted proposal. Replays of an existing occurrence require exact payload equality. In this fixture a prepared but unpublished or corrupted nonempty tail is not reused; this conservative behavior is local to the test adapter, not a new PNStore or AUX rule. No real crash, power-loss, directory durability or machine reboot asserted; fsync-backed process reopen and simulated incomplete publication/corruption only.

## Reproduce

From this directory:
    bash build_palace_store.sh .. /path/to/pinned-browser /path/to/extracted-codec /path/to/pnstore_media.S

Linux x86-64 AVX2, cc/GNU assembler, libc/libm, objcopy, Bash and core utilities. Builds both binaries from pinned source in a temporary directory, exercises the exact local persistence bridge and removes scratch artifacts. No V2 archive required for this isolated suite. Full earlier Palace/browser regression has its own build_palace.sh. All 14 source checksum checks and both native compilations succeeded. See LOCAL_BUILD_RESULTS.txt.

## Evidence and remaining work

16 test groups passed, 12 expected rejections passed. Fifteen generations filled without replacing prior committed payloads; no append beyond physical fixture capacity. Restored 36D phases and exact original Palace output match; matched memory intervention remains effective after restore, zero-gain control matches. Previous valid HEAD is recovered for tested latest HEAD/extent corruption; invalid superblock, both HEADs and damaged ancestor rejected. Unpublished prepared tail is not visible. This is not exhaustive hostile-media validation, nor a general proof of exactly-once effects across arbitrary devices.

Next production binding must use existing PNV-State-Memory checkpoint identity and ADMIT/VERIFIED_DESCENT, authenticated DNCrypt AAD/envelope, PNStore/PNCAP/AUX backend and actual source-owned occurrence. Real semantic recall and KAKU/RADICAL binding, Kepler–Collatz/holonomy, resident PNAML and full runtime restart remain open. The current environment has no live NOEMA surface. No license or CI changes.
