# Play Console: R8 / memory optimization

## What Play checks

Google Play’s **Technical quality → App optimization** panel expects release AABs to use **R8** (shrink, optimize, obfuscate) and, for larger apps, at least **~25%** optimization/shrinking/obfuscation on DEX. See [Play technical quality requirements](https://support.google.com/googleplay/android-developer/answer/17492799) and [Enable app optimization with R8](https://developer.android.com/topic/performance/app-optimization/enable-app-optimization).

## Rivox release configuration (build 24+)

| Setting | Location |
|--------|----------|
| `isMinifyEnabled = true` | `android/app/build.gradle.kts` release |
| `isShrinkResources = true` | same |
| `proguard-android-optimize.txt` + `proguard-rules.pro` | same |
| R8 full mode | `android.enableR8.fullMode=true` in `gradle.properties` |
| Optimized resource shrinking | `android.r8.optimizedResourceShrinking=true` (AGP 8.13) |
| Crashlytics mapping upload | Enabled when `android/key.properties` exists and `uploadCrashlyticsMapping=true` |
| Flutter shrink | Flutter Gradle plugin (default on) |

## Why build 23 could still show the recommendation

1. **Mapping upload was disabled** for all release builds (including Play uploads), so Play/Crashlytics did not receive R8 mapping metadata.
2. **AGP 8.13** — Play also recommends **AGP 9.0+** (tracked as backlog B45 part 2; migration needs `resValues`, new DSL, Kotlin compilerOptions).
3. After upload, check **App bundle explorer → DEX optimization** for the new bundle.

## Build a Play-ready AAB

```powershell
$env:TEMP='D:\Temp'; $env:TMP='D:\Temp'; $env:GRADLE_USER_HOME='D:\GradleHome'
flutter clean
flutter build appbundle --release --dart-define-from-file=tool/.local_dart_defines.json
```

Or split APKs: `.\tool\build_release_apk.ps1`

Without `--dart-define-from-file`, Built-in AI shows *“not configured in this build”* — BYOK in Settings still works.

Output: `build/app/outputs/bundle/release/app-release.aab`

If Kotlin fails with “different roots” (project on D:, pub cache on C:), keep `kotlin.incremental=false` in `android/gradle.properties` or move `PUB_CACHE` to the same drive as the project.

If R8 fails with `OutOfMemoryError: Metaspace`, raise `MaxMetaspaceSize` in `org.gradle.jvmargs` (this repo uses 1024m) and set `org.gradle.workers.max=1` for release builds.

## Local release without mapping upload

In `android/gradle.properties`:

```properties
uploadCrashlyticsMapping=false
```
