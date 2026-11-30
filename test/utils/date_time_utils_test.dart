import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:move_sketch/utils/date_time_utils.dart';

class _Timestamp {
  final DateTime _dateTime;

  const _Timestamp(this._dateTime);

  DateTime toDate() => _dateTime;
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('ko');
  });

  group('parseDateTime', () {
    test('DateTime 입력은 그대로 반환한다', () {
      final dateTime = DateTime(2026, 5, 10, 14, 30);

      expect(parseDateTime(dateTime), dateTime);
    });

    test('덕 타이핑 Timestamp 입력은 toDate() 결과로 변환한다', () {
      final expected = DateTime(2026, 5, 10, 9, 0);
      final fakeTimestamp = _Timestamp(expected);

      expect(parseDateTime(fakeTimestamp), expected);
    });

    test('유효한 ISO-8601 문자열과 Epoch 밀리초 정수를 DateTime으로 파싱한다', () {
      final expected = DateTime.utc(2026, 5, 10, 12, 0, 0);

      expect(parseDateTime('2026-05-10T12:00:00.000Z'), expected);
      expect(
        parseDateTime(expected.millisecondsSinceEpoch),
        DateTime.fromMillisecondsSinceEpoch(expected.millisecondsSinceEpoch),
      );
    });

    test('null 또는 파싱 불가 입력 시 fallback이 있으면 fallback을 반환한다', () {
      final fallback = DateTime(2026, 1, 1);

      expect(parseDateTime(null, fallback: fallback), fallback);
      expect(parseDateTime('invalid-date', fallback: fallback), fallback);
      expect(parseDateTime(12.34, fallback: fallback), fallback);
    });
  });

  group('tryParseDateTime', () {
    test('유효하지 않은 입력이나 null에 대해 null을 반환한다', () {
      expect(tryParseDateTime(null), isNull);
      expect(tryParseDateTime('not-a-date'), isNull);
      expect(tryParseDateTime(true), isNull);
    });

    test('DateTime, Timestamp, ISO 문자열, 정수를 정상 파싱한다', () {
      final expected = DateTime(2026, 7, 20, 8, 15);

      expect(tryParseDateTime(expected), expected);
      expect(tryParseDateTime(_Timestamp(expected)), expected);
      expect(tryParseDateTime('2026-07-20T08:15:00'), expected);
      expect(
        tryParseDateTime(expected.millisecondsSinceEpoch),
        DateTime.fromMillisecondsSinceEpoch(expected.millisecondsSinceEpoch),
      );
    });
  });

  group('DateTimeFormatting', () {
    test('표준 UI 및 파일명 포맷 문자열을 올바르게 생성한다', () {
      // 2026-05-10은 일요일입니다.
      final target = DateTime(2026, 5, 10, 7, 5, 9);

      expect(target.formattedTime, '07:05');
      expect(target.formattedDateDot, '2026.05.10');
      expect(target.formattedDateWithDay, '2026-05-10 (일)');
      expect(target.formattedFeedTime, '05/10 (일) 07:05');
      expect(target.formattedHeaderDate, '5월 10일 일요일');
      expect(target.formattedYearMonth, '2026년 5월');
      expect(target.formattedFileTimestamp, '20260510_070509');
    });
  });
}
