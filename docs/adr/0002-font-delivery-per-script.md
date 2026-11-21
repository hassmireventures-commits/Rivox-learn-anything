# ADR 0002 - Font delivery per script

**Status:** Accepted
**Date:** 2026-11-07 (proposed); 2026-11-08 (accepted)
**Owners:** Product (typeface, budget); legal (licence)
**Accepted by:** product owner, 2026-11-08
**Source:** `docs/designs/rivox_m3_redesign_handoff.md` 6.2, Q3; EGM review findings D2/N5 (`docs/designs/rivox_m3_review/`)

## Context

The UI font is Poppins via `google_fonts`, fetched at runtime. REA found no font file in the release APK. The locale fallbacks for 6 of the 11 shipped languages (NotoSansTamil, NotoSansTelugu, NotoSansDevanagari, NotoNaskhArabic, NotoSansSC, NotoSansJP; `lib/core/locale/locale_font_store.dart:14-18, 103-121`) are also fetched at runtime. Turning off runtime fetching globally would remove them. This branch is focused on shrinking the APK (`docs/R8_PLAY_OPTIMIZATION.md`).

**Measured file sizes** (uncompressed TTF in `github.com/google/fonts`, `ofl/`, checked 2026-11-08). All are OFL; each directory carries `OFL.txt`.

| Family | File | Size |
|---|---|---|
| Roboto Flex | `RobotoFlex[GRAD,XOPQ,XTRA,YOPQ,YTAS,YTDE,YTFI,YTLC,YTUC,opsz,slnt,wdth,wght].ttf` | 1,787,292 B |
| Noto Sans Tamil | `NotoSansTamil[wdth,wght].ttf` | 340,668 B |
| Noto Sans Telugu | `NotoSansTelugu[wdth,wght].ttf` | 888,808 B |
| Noto Sans Devanagari (hi) | `NotoSansDevanagari[wdth,wght].ttf` | 641,944 B |
| Noto Naskh Arabic | `NotoNaskhArabic[wght].ttf` | 307,592 B |
| Noto Sans SC (zh) | `NotoSansSC[wght].ttf` | 17,772,300 B |
| Noto Sans JP (ja) | `NotoSansJP[wght].ttf` | 9,589,900 B |

The release arm64 APK is 50,648,461 B today (REA, `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`, 2026-10-31).

## Options

1. **Bundle every family:** about 31.3 MB uncompressed; offline-safe; rejected on size.
2. **Keep fetching everything at runtime:** smallest APK, but first launch offline uses the system font and goldens are non-deterministic; rejected.
3. **Per-script mix (chosen).**

## Decision

1. **UI typeface:** Roboto Flex (OFL), bundled as an asset. It replaces Poppins in the new M3 theme only. The current theme keeps Poppins until the Phase 4 global switch. Google Sans Flex is not used.
2. **Bundled:**
   - Roboto Flex (Latin, also used for en, es, fr, de, pt).
   - Noto Sans Tamil, Noto Sans Telugu, Noto Sans Devanagari and Noto Naskh Arabic.
   - Total: 3,966,304 B uncompressed.
3. **On-demand:**
   - Noto Sans SC and Noto Sans JP stay on `google_fonts` runtime fetching.
   - Until downloaded, zh and ja text uses the system CJK font.
   - Runtime fetching stays enabled for these two families only.
4. **Offline first launch:**
   - Every bundled script renders in its designed font.
   - zh and ja render in the system font until the download completes.
5. **APK budget:** the bundled fonts may add at most **+3.0 MB** to the arm64 release APK (`flutter build apk --release --split-per-abi`). This is measured against the 50,648,461 B baseline above, rebuilt at HEAD in Phase 0.
   - If the measured delta is above the budget, first subset Roboto Flex to the wght and opsz axes and re-measure; if still above, move Noto Sans Telugu (the largest Indic family) to on-demand and re-measure.
   - The measurement method and where it is recorded are defined in `docs/designs/rivox_m3_implementation_plan.md`.
6. **Licence gate (Q3): passed.** All chosen families are OFL 1.1. The OFL text is shipped with the fonts (`assets/fonts/OFL.txt`). The fonts appear in the app's licence page through `LicenseRegistry`.

## Consequences

- `pubspec.yaml` gains a `fonts:` block, and `assets/fonts/` holds the 5 bundled families and `OFL.txt`.
- `locale_font_store.dart` resolves bundled families by asset name, and keeps `google_fonts` only for SC and JP.
- Test fonts for goldens are loaded from `test/fonts/` in `test/flutter_test_config.dart`, not from pubspec, so they do not ship.
- Roboto Flex has 13 variation axes. If the budget is tight, a subset (wght and opsz only) is the first optimisation, before dropping any script.
