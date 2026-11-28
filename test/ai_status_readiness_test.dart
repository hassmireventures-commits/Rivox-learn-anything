import 'package:ai_quiz_app/core/services/ai_readiness_service.dart';
import 'package:ai_quiz_app/core/services/ai_status_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('aiCheckStatusForReadinessIssue', () {
    test('no connection maps to noConnection badge state', () {
      expect(
        aiCheckStatusForReadinessIssue(AiReadinessIssue.noConnection),
        AiProviderCheckStatus.noConnection,
      );
    });

    test('handshake failure maps to unavailable not generic offline', () {
      expect(
        aiCheckStatusForReadinessIssue(AiReadinessIssue.unavailable),
        AiProviderCheckStatus.unavailable,
      );
    });

    test('missing provider maps to unavailable', () {
      expect(
        aiCheckStatusForReadinessIssue(AiReadinessIssue.noProvider),
        AiProviderCheckStatus.unavailable,
      );
    });
  });
}
