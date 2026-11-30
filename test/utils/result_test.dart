import 'package:flutter_test/flutter_test.dart';
import 'package:move_sketch/utils/result.dart';

void main() {
  group('Result', () {
    test('Result.ok 생성 시 Ok 타입과 값을 보관한다', () {
      const result = Result.ok(42);

      expect(result, isA<Ok<int>>());
      switch (result) {
        case Ok(:final value):
          expect(value, 42);
        case Error():
          fail('Error 분기에 도달하면 안 됩니다.');
      }
    });

    test('Result.error 생성 시 Error 타입과 예외를 보관한다', () {
      final exception = Exception('테스트 오류');
      final result = Result<int>.error(exception);

      expect(result, isA<Error<int>>());
      switch (result) {
        case Ok():
          fail('Ok 분기에 도달하면 안 됩니다.');
        case Error(:final error):
          expect(error, same(exception));
      }
    });
  });
}
