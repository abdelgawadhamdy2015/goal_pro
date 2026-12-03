import 'package:flutter_test/flutter_test.dart';
import 'package:goal_pro/core/error/failure.dart';

void main() {
  group('Failure.fromStatus', () {
    test('maps status codes to types', () {
      expect(Failure.fromStatus(401).type, FailureType.unauthorized);
      expect(Failure.fromStatus(402).type, FailureType.paymentRequired);
      expect(Failure.fromStatus(403).type, FailureType.forbidden);
      expect(Failure.fromStatus(409).type, FailureType.conflict);
      expect(Failure.fromStatus(422).type, FailureType.validation);
      expect(Failure.fromStatus(429).type, FailureType.rateLimited);
      expect(Failure.fromStatus(503).type, FailureType.server);
      expect(Failure.fromStatus(418).type, FailureType.unknown);
    });

    test('402 + PARENT_PLUS_REQUIRED is a parent plus failure', () {
      final f = Failure.fromStatus(402, errorCode: 'PARENT_PLUS_REQUIRED');
      expect(f.type, FailureType.parentPlusRequired);
    });

    test('fieldError returns the first message or null', () {
      final f = Failure.fromStatus(422, fieldErrors: const {
        'phone': ['Invalid number', 'Another'],
        'password': [],
      });
      expect(f.fieldError('phone'), 'Invalid number');
      expect(f.fieldError('password'), isNull);
      expect(f.fieldError('missing'), isNull);
      expect(f.hasFieldErrors, isTrue);
    });
  });
}
