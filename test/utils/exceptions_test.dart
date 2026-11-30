import 'package:flutter_test/flutter_test.dart';
import 'package:move_sketch/utils/exceptions.dart';

void main() {
  group('AppException', () {
    test('기본 예외의 toString()은 타입명과 메시지를 포함한다', () {
      const exception = ValidationException('잘못된 입력입니다.');

      expect(exception.message, '잘못된 입력입니다.');
      expect(exception.cause, isNull);
      expect(exception.toString(), 'ValidationException: 잘못된 입력입니다.');
    });

    test('cause가 전달된 예외의 toString()은 원인 정보를 함께 포함한다', () {
      final rootCause = FormatException('bad format');
      final exception = DatabaseException('DB 파싱 오류', cause: rootCause);

      expect(exception.cause, same(rootCause));
      expect(
        exception.toString(),
        'DatabaseException: DB 파싱 오류 (원인: $rootCause)',
      );
    });

    test('ApiException의 toString()은 statusCode와 cause를 함께 포맷한다', () {
      const simpleApiError = ApiException('요청 실패', statusCode: 404);
      final detailedApiError = ApiException(
        '서버 오류',
        statusCode: 500,
        cause: Exception('timeout'),
      );

      expect(simpleApiError.toString(), 'ApiException: 요청 실패 (HTTP 404)');
      expect(
        detailedApiError.toString(),
        contains('ApiException: 서버 오류 (HTTP 500) (원인: '),
      );
    });
  });
}
