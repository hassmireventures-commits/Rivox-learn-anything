# Signed release split APKs with Built-in AI / Whisper keys baked in.
# Requires: android/key.properties, tool/.local_dart_defines.json (gitignored)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$defines = Join-Path $PSScriptRoot '.local_dart_defines.json'
if (-not (Test-Path -LiteralPath $defines)) {
  Write-Error "Missing $defines - copy from docs/BUILT_IN_AI.md (BUILT_IN_AI_API_KEY, WHISPER_API_KEY)."
}
$env:TEMP = if ($env:TEMP) { $env:TEMP } else { 'D:\Temp' }
$env:TMP = $env:TEMP
if (-not $env:GRADLE_USER_HOME) { $env:GRADLE_USER_HOME = 'D:\GradleHome' }
Set-Location $root
flutter build apk --release --split-per-abi --dart-define-from-file=tool/.local_dart_defines.json
Write-Host "APKs: build/app/outputs/flutter-apk/"
