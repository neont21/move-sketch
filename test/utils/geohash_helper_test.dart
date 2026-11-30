import 'package:flutter_test/flutter_test.dart';
import 'package:move_sketch/utils/geohash_helper.dart';

void main() {
  group('GeohashHelper.encode', () {
    test('서울시청 좌표를 기본 정밀도(8자리) 및 지정 정밀도로 인코딩한다', () {
      final defaultHash = GeohashHelper.encode(37.5665, 126.9780);
      final sixCharHash = GeohashHelper.encode(37.5665, 126.9780, precision: 6);

      expect(defaultHash.length, GeohashHelper.defaultPrecision);
      expect(sixCharHash, 'wydm9q');
      expect(defaultHash.startsWith(sixCharHash), isTrue);
    });

    test('원점(0.0, 0.0) 및 경계 좌표를 유효한 Base32 문자열로 인코딩한다', () {
      expect(GeohashHelper.encode(0.0, 0.0), 's0000000');
      expect(GeohashHelper.encode(-90.0, -180.0, precision: 5), '00000');
      expect(GeohashHelper.encode(90.0, 180.0, precision: 5), 'zzzzz');
    });

    test('위도 또는 경도가 허용 범위를 벗어나면 ArgumentError를 던진다', () {
      expect(() => GeohashHelper.encode(-90.1, 0.0), throwsArgumentError);
      expect(() => GeohashHelper.encode(90.1, 0.0), throwsArgumentError);
      expect(() => GeohashHelper.encode(0.0, -180.1), throwsArgumentError);
      expect(() => GeohashHelper.encode(0.0, 180.1), throwsArgumentError);
    });
  });
}