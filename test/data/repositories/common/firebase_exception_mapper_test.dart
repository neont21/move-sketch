import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:move_sketch/data/repositories/common/firebase_exception_mapper.dart';
import 'package:move_sketch/utils/exceptions.dart';

void main() {
  group('FirebaseExceptionMapper.toAppException', () {
    test('네트워크 관련 오류 코드는 NetworkException으로 변환한다', () {
      for (final code in [
        'unavailable',
        'deadline-exceeded',
        'retry-limit-exceeded',
      ]) {
        final exception = FirebaseException(
          plugin: 'cloud_firestore',
          code: code,
        );

        final mapped = exception.toAppException();

        expect(mapped, isA<NetworkException>());
        expect(mapped.cause, same(exception));
      }
    });

    test('권한 및 인증 관련 오류 코드는 AuthException으로 변환한다', () {
      final permissionDenied = FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
      );
      final unauthorized = FirebaseException(
        plugin: 'firebase_storage',
        code: 'unauthorized',
      );
      final unauthenticated = FirebaseException(
        plugin: 'cloud_firestore',
        code: 'unauthenticated',
      );

      final mappedPermission = permissionDenied.toAppException();
      final mappedUnauthorized = unauthorized.toAppException();
      final mappedUnauthenticated = unauthenticated.toAppException();

      expect(mappedPermission, isA<AuthException>());
      expect(mappedPermission.message, '해당 작업에 대한 접근 권한이 없습니다.');
      expect(mappedUnauthorized, isA<AuthException>());
      expect(mappedUnauthorized.message, '해당 작업에 대한 접근 권한이 없습니다.');
      expect(mappedUnauthenticated, isA<AuthException>());
      expect(mappedUnauthenticated.message, '인증 정보가 만료되었습니다. 다시 로그인해 주세요.');
    });

    test('할당량 초과 오류 코드는 DatabaseException으로 변환한다', () {
      for (final code in ['resource-exhausted', 'quota-exceeded']) {
        final exception = FirebaseException(
          plugin: 'cloud_firestore',
          code: code,
        );

        final mapped = exception.toAppException();

        expect(mapped, isA<DatabaseException>());
        expect(mapped.message, '요청 한도를 초과했습니다. 잠시 후 다시 시도해 주세요.');
        expect(mapped.cause, same(exception));
      }
    });

    test('리소스 미발견 오류 코드는 NotFoundException으로 변환한다', () {
      for (final code in ['not-found', 'object-not-found']) {
        final exception = FirebaseException(
          plugin: 'firebase_storage',
          code: code,
        );

        final mapped = exception.toAppException();

        expect(mapped, isA<NotFoundException>());
        expect(mapped.message, '요청한 데이터를 찾을 수 없습니다.');
        expect(mapped.cause, same(exception));
      }
    });

    test(
      '정의되지 않은 오류 코드는 defaultMessage와 message 조합 규칙에 따라 DatabaseException으로 변환한다',
      () {
        final withMessage = FirebaseException(
          plugin: 'cloud_firestore',
          code: 'internal',
          message: '서버 내부 오류',
        );
        final withoutMessage = FirebaseException(
          plugin: 'cloud_firestore',
          code: 'aborted',
        );

        final mappedWithDefaultAndMessage = withMessage.toAppException(
          defaultMessage: '세션 저장 실패',
        );
        final mappedWithDefaultOnly = withoutMessage.toAppException(
          defaultMessage: '세션 저장 실패',
        );
        final mappedWithMessageOnly = withMessage.toAppException();
        final mappedFallback = withoutMessage.toAppException();

        expect(mappedWithDefaultAndMessage, isA<DatabaseException>());
        expect(mappedWithDefaultAndMessage.message, '세션 저장 실패 (서버 내부 오류)');
        expect(mappedWithDefaultOnly.message, '세션 저장 실패 (aborted)');
        expect(mappedWithMessageOnly.message, '서버 내부 오류');
        expect(mappedFallback.message, '데이터베이스 작업 중 오류가 발생했습니다.');
      },
    );
  });

  group('FirebaseAuthExceptionMapper.toAuthException', () {
    test('각 FirebaseAuth 오류 코드에 대응하는 한국어 AuthException 메시지로 변환한다', () {
      final expectedMessages = <String, String>{
        'user-not-found': '가입되지 않은 계정입니다.',
        'user-mismatch': '현재 로그인된 계정과 일치하지 않는 소셜 계정입니다.',
        'wrong-password': '비밀번호가 올바르지 않습니다.',
        'email-already-in-use': '이미 가입된 이메일입니다.',
        'invalid-email': '유효하지 않은 이메일 형식입니다.',
        'weak-password': '비밀번호는 6자리 이상이어야 합니다.',
        'user-disabled': '이용이 정지된 계정입니다.',
        'too-many-requests': '요청이 너무 많습니다. 잠시 후 다시 시도해 주세요.',
        'requires-recent-login': '보안을 위해 다시 로그인한 후 시도해 주세요.',
        'network-request-failed': '네트워크 연결을 확인해 주세요.',
        'operation-not-allowed': '현재 지원되지 않는 방식입니다.',
      };

      for (final entry in expectedMessages.entries) {
        final exception = FirebaseAuthException(code: entry.key);
        final mapped = exception.toAuthException();

        expect(mapped, isA<AuthException>());
        expect(mapped.message, entry.value);
        expect(mapped.cause, same(exception));
      }
    });

    test(
      'no-current-user 및 already-verified는 전달된 message를 우선 사용하고 없으면 기본 문구를 사용한다',
      () {
        final noUserWithMessage = FirebaseAuthException(
          code: 'no-current-user',
          message: '커스텀 로그인 필요',
        );
        final noUserWithoutMessage = FirebaseAuthException(
          code: 'no-current-user',
        );
        final verifiedWithMessage = FirebaseAuthException(
          code: 'already-verified',
          message: '커스텀 인증 완료',
        );
        final verifiedWithoutMessage = FirebaseAuthException(
          code: 'already-verified',
        );

        expect(noUserWithMessage.toAuthException().message, '커스텀 로그인 필요');
        expect(
          noUserWithoutMessage.toAuthException().message,
          '로그인된 사용자가 없습니다.',
        );
        expect(verifiedWithMessage.toAuthException().message, '커스텀 인증 완료');
        expect(
          verifiedWithoutMessage.toAuthException().message,
          '이미 이메일 인증이 완료된 계정입니다.',
        );
      },
    );

    test('invalid-credential 및 미정의 코드는 defaultMessage와 message 조합 규칙을 따른다', () {
      final invalidWithMessage = FirebaseAuthException(
        code: 'invalid-credential',
        message: '만료된 토큰',
      );
      final invalidWithoutMessage = FirebaseAuthException(
        code: 'invalid-credential',
      );
      final unknownWithMessage = FirebaseAuthException(
        code: 'custom-auth-error',
        message: '상세 원인',
      );
      final unknownWithoutMessage = FirebaseAuthException(
        code: 'custom-auth-error',
      );

      expect(
        invalidWithMessage.toAuthException(defaultMessage: '소셜 로그인 실패').message,
        '소셜 로그인 실패 (만료된 토큰)',
      );
      expect(
        invalidWithoutMessage
            .toAuthException(defaultMessage: '소셜 로그인 실패')
            .message,
        '소셜 로그인 실패 (invalid-credential)',
      );
      expect(invalidWithMessage.toAuthException().message, '만료된 토큰');
      expect(
        invalidWithoutMessage.toAuthException().message,
        '인증 자격 증명이 올바르지 않습니다.',
      );

      expect(
        unknownWithMessage.toAuthException(defaultMessage: '인증 실패').message,
        '인증 실패 (상세 원인)',
      );
      expect(
        unknownWithoutMessage.toAuthException(defaultMessage: '인증 실패').message,
        '인증 실패 (custom-auth-error)',
      );
      expect(unknownWithMessage.toAuthException().message, '상세 원인');
      expect(
        unknownWithoutMessage.toAuthException().message,
        '인증 처리 중 오류가 발생했습니다.',
      );
    });
  });
}
