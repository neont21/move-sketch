import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:move_sketch/domain/models/session/location_point.dart';
import 'package:move_sketch/utils/polyline_utils.dart';

void main() {
  group('PolylineUtils.encodePolyline / decodePolyline', () {
    test('표준 Google Encoded Polyline 예제 좌표와 정확히 일치하게 인코딩 및 디코딩한다', () {
      const samplePoints = [
        LatLng(38.5, -120.2),
        LatLng(40.7, -120.95),
        LatLng(43.252, -126.453),
      ];
      const expectedEncoded = '_p~iF~ps|U_ulLnnqC_mqNvxq`@';

      final encoded = PolylineUtils.encodePolyline(samplePoints);
      expect(encoded, expectedEncoded);

      final decoded = PolylineUtils.decodePolyline(encoded);
      expect(decoded.length, samplePoints.length);
      for (int index = 0; index < samplePoints.length; index++) {
        expect(
          decoded[index].latitude,
          closeTo(samplePoints[index].latitude, 1e-5),
        );
        expect(
          decoded[index].longitude,
          closeTo(samplePoints[index].longitude, 1e-5),
        );
      }
    });

    test('빈 좌표 목록과 빈 인코딩 문자열을 안전하게 처리한다', () {
      expect(PolylineUtils.encodePolyline(const []), isEmpty);
      expect(PolylineUtils.decodePolyline(''), isEmpty);
    });
  });

  group('PolylineUtils.simplify / simplifyLocationPoints', () {
    test('좌표 개수가 3개 미만이면 원본 목록을 그대로 반환한다', () async {
      const twoPoints = [LatLng(37.5, 127.0), LatLng(37.501, 127.001)];

      final simplified = await PolylineUtils.simplify(twoPoints);
      expect(simplified, twoPoints);
    });

    test('직선 상의 중간 좌표는 제거하고 급격한 꺾임 지점은 보존한다', () async {
      const points = [
        LatLng(37.5000, 127.0000),
        LatLng(37.5005, 127.0005), // 선분 위의 중간점 -> 제거 대상
        LatLng(37.5010, 127.0010),
        LatLng(37.5020, 127.0000), // 크게 벗어난 꼭짓점 -> 보존 대상
        LatLng(37.5030, 127.0010),
      ];

      final simplified = await PolylineUtils.simplify(points, epsilon: 0.00005);

      expect(simplified.length, lessThan(points.length));
      expect(simplified.first, points.first);
      expect(simplified.last, points.last);
      expect(simplified, contains(const LatLng(37.5020, 127.0000)));
    });

    test('computeThreshold 이상인 대용량 좌표도 백그라운드 Isolate 경로로 단순화한다', () async {
      final baseTime = DateTime(2026, 5, 10, 8, 0);
      final densePoints = List.generate(
        120,
        (index) => LocationPoint(
          latitude: 37.5 + (index * 0.0001),
          longitude: 127.0 + (index * 0.0001),
          timestamp: baseTime.add(Duration(seconds: index)),
        ),
      );

      final simplified = await PolylineUtils.simplifyLocationPoints(
        densePoints,
        epsilon: 0.00005,
        computeThreshold: 100,
      );

      expect(simplified.length, 2);
      expect(simplified.first.latitude, closeTo(37.5, 1e-6));
      expect(simplified.last.latitude, closeTo(37.5 + 119 * 0.0001, 1e-6));
    });
  });
}
