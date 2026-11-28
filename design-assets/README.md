# design-assets

Source artwork that is not shipped in the app. Files here are not listed in
`pubspec.yaml`, so they add nothing to the APK.

`branding/` holds images that were bundled under `assets/branding/` but are not
referenced by the app (checked 2026-11-08 across `lib/`, `android/` and
`pubspec.yaml`): `feature_image.png` (1.7 MB), `learn_anything_logo.png`
(1.6 MB), `rivox_feature_graphic.png` (72 KB, Play feature graphic source) and
`app_icon.png` (44 KB, byte-identical to `assets/branding/rivox_logo.png`).
The website uses its own copies under `hosting/assets/`.
