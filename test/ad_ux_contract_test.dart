import 'package:flutter_test/flutter_test.dart';

import 'package:ai_quiz_app/core/constants/ad_ux_contract.dart';

void main() {
  test('full banner height only when loaded and online', () {
    expect(
      AdUxContract.reservesFullBannerHeight(loaded: false, offline: false),
      isFalse,
    );
    expect(
      AdUxContract.reservesFullBannerHeight(loaded: true, offline: false),
      isTrue,
    );
    expect(
      AdUxContract.reservesFullBannerHeight(loaded: true, offline: true),
      isFalse,
    );
  });
}
