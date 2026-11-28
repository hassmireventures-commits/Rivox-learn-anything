/// Layout rules for banner ads — no full-size placeholder without a loaded creative.
abstract final class AdUxContract {
  /// Max height while loading; never use [AdSize.banner] height until loaded.
  static const double loadingIndicatorHeight = 28;

  /// Full banner slot is reserved only when an ad creative is on screen.
  static bool reservesFullBannerHeight({required bool loaded, required bool offline}) {
    if (offline) return false;
    return loaded;
  }
}
