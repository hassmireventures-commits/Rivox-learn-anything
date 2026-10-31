import 'package:ai_quiz_app/core/constants/product_experience_flags.dart';
import 'package:ai_quiz_app/shared/widgets/chat_entry_fab.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('four-tab shell never shows global chat FAB', () {
    expect(ProductExperienceFlags.agenticFourTabShell, isTrue);
    expect(
      shouldShowChatEntryFab(pushedRoute: null, shellPath: '/dashboard'),
      isFalse,
    );
    expect(
      shouldShowChatEntryFab(pushedRoute: null, shellPath: '/ask'),
      isFalse,
    );
  });

  test('legacy shell shows FAB on tab root only', () {
    expect(
      shouldShowChatEntryFab(
        pushedRoute: null,
        shellPath: '/dashboard',
        agenticFourTabShell: false,
      ),
      isTrue,
    );
    expect(
      shouldShowChatEntryFab(
        pushedRoute: '/settings',
        shellPath: '/dashboard',
        agenticFourTabShell: false,
      ),
      isFalse,
    );
  });
}
