# APK size against the ADR 0002 font budget

Budget: the arm64 release APK may grow by at most 3,000,000 bytes over the Phase 0 baseline (ADR 0002). Method: `docs/designs/rivox_m3_implementation_plan.md` section 7.

Command: `flutter build apk --release --split-per-abi --dart-define-from-file=tool/.local_dart_defines.json`

| Date | Phase | Commit | arm64 bytes | Delta | Result |
|---|---|---|---|---|---|
| 2026-11-08 | Phase 0 baseline | `2db92bf` (1.1.2 build 25) | 50,648,461 | 0 | baseline |

Other ABIs at the baseline, for reference: armeabi-v7a 45,076,477 B; x86_64 53,040,517 B.

arm64 sha256: `bd4ed2d1b4a181636de677d34982ae90a277e020c117d35ad4205889d9e84681`. It is byte-identical in size to the 2026-10-31 build of the same version recorded in ADR 0002.
