import 'package:flutter_test/flutter_test.dart';
import 'package:move_sketch/domain/models/enums/activity_type.dart';
import 'package:move_sketch/domain/models/enums/interval_phase.dart';
import 'package:move_sketch/domain/models/enums/mission_axis.dart';
import 'package:move_sketch/domain/models/enums/session_status.dart';
import 'package:move_sketch/domain/models/enums/sketch_slot.dart';
import 'package:move_sketch/domain/models/enums/sync_status.dart';
import 'package:move_sketch/domain/models/fixed/mission_template.dart';
import 'package:move_sketch/domain/models/fixed/sketch_composition.dart';
import 'package:move_sketch/domain/models/session/interval_tracking_state.dart';
import 'package:move_sketch/domain/models/session/location_point.dart';
import 'package:move_sketch/domain/models/session/mission_instance.dart';
import 'package:move_sketch/domain/models/session/session_result.dart';
import 'package:move_sketch/domain/models/session/tracking_session.dart';

void main() {
  final baseTime = DateTime(2026, 6, 1, 8, 0, 0);

  LocationPoint makePoint(int offsetSeconds, double lat, double lng) {
    return LocationPoint(
      latitude: lat,
      longitude: lng,
      timestamp: baseTime.add(Duration(seconds: offsetSeconds)),
    );
  }

  group('TrackingSession', () {
    test('start()는 active 상태와 함께 하위 미션에 동일한 sessionId를 바인딩한다', () {
      final template = MissionTemplate.getTemplatesFor(
        ActivityType.jogging,
      ).first;
      final mission = MissionInstance.fromTemplate(
        template: template,
        id: 'mission-1',
      );

      final session = TrackingSession.start(
        userId: 'user-1',
        activityType: ActivityType.jogging,
        missions: [mission],
        customId: 'session-1',
      );

      expect(session.id, 'session-1');
      expect(session.status, SessionStatus.active);
      expect(session.missions.single.sessionId, 'session-1');
    });

    test('addPoint()는 원본을 변경하지 않고 좌표를 추가한 새 인스턴스를 반환한다', () {
      final original = TrackingSession(
        id: 'session-1',
        userId: 'user-1',
        activityType: ActivityType.jogging,
        startedAt: baseTime,
      );
      final point = makePoint(5, 37.5665, 126.9780);

      final updated = original.addPoint(point);

      expect(original.pathPoints, isEmpty);
      expect(original.startLocation, isNull);
      expect(updated.pathPoints, [point]);
      expect(updated.startLocation, point);
      expect(updated.lastLocation, point);
      expect(updated.endedAt, point.timestamp);
    });

    test('isValidSession은 거리 10m 이상 및 좌표 3개 이상 조건을 모두 만족해야 true다', () {
      final threePoints = [
        makePoint(0, 37.5665, 126.9780),
        makePoint(5, 37.5666, 126.9781),
        makePoint(10, 37.5667, 126.9782),
      ];

      final shortSession = TrackingSession(
        id: 's1',
        userId: 'u1',
        activityType: ActivityType.jogging,
        startedAt: baseTime,
        distanceInMeters: 9.9,
        pathPoints: threePoints,
      );
      final validSession = shortSession.copyWith(distanceInMeters: 10.0);

      expect(shortSession.isValidSession, isFalse);
      expect(validSession.isValidSession, isTrue);
    });
  });

  group('MissionInstance', () {
    test('evaluateWith()는 달성 티어에 따라 보상 파츠 ID를 해금하고 불변성을 유지한다', () {
      final distanceTemplate = MissionTemplate.getTemplatesFor(
        ActivityType.jogging,
      ).firstWhere((template) => template.axis == MissionAxis.distance);
      final initial = MissionInstance.fromTemplate(
        template: distanceTemplate,
        id: 'm1',
        sessionId: 's1',
      );

      final unachieved = initial.evaluateWith(0.5, distanceTemplate);
      expect(unachieved.achievedTier, 0);
      expect(unachieved.partId, isNull);

      final achieved = unachieved.evaluateWith(
        distanceTemplate.tiers.first.threshold,
        distanceTemplate,
      );
      expect(achieved.achievedTier, greaterThanOrEqualTo(1));
      expect(achieved.partId, isNotNull);
      expect(initial.achievedTier, 0);
    });

    test('toMap / fromMap 왕복 직렬화가 모든 필드를 보존한다', () {
      const original = MissionInstance(
        id: 'm1',
        sessionId: 's1',
        missionTemplateId: 'jogging_distance',
        axis: MissionAxis.distance,
        baselineValue: 3.5,
        currentValue: 5.0,
        achievedTier: 2,
        partId: 'part_1',
      );

      final restored = MissionInstance.fromMap(original.toMap());
      expect(restored, original);
    });
  });

  group('IntervalTrackingState', () {
    test('질주 구간 7초 이상 유지 후 회복 구간 10초 이상 유지 시 count가 1 증가한다', () {
      const initial = IntervalTrackingState();

      // 기준 페이스 360초/km, 질주 기준 <= 320초/km -> 300초/km로 fastPhase 진입
      final fastEntered = initial.evaluate(
        currentPaceInSeconds: 300,
        rollingBaselinePaceInSeconds: 360,
        timestamp: baseTime,
      );
      expect(fastEntered.phase, IntervalPhase.fastPhase);

      // 7초 유지 후 recoveryPhase 진입
      final recoveryEntered = fastEntered.evaluate(
        currentPaceInSeconds: 300,
        rollingBaselinePaceInSeconds: 360,
        timestamp: baseTime.add(const Duration(seconds: 7)),
      );
      expect(recoveryEntered.phase, IntervalPhase.recoveryPhase);

      // 회복 페이스(350초/km >= 360 - 15) 10초 유지 시 사이클 완료 및 count 1 증가
      final completed = recoveryEntered.evaluate(
        currentPaceInSeconds: 350,
        rollingBaselinePaceInSeconds: 360,
        timestamp: baseTime.add(const Duration(seconds: 17)),
      );
      expect(completed.phase, IntervalPhase.idle);
      expect(completed.count, 1);
    });
  });

  group('SessionResult', () {
    test('toMap / fromMap 왕복 직렬화와 copyWith 불변성이 정상 동작한다', () {
      final start = makePoint(0, 37.5665, 126.9780);
      final waypoint = makePoint(300, 37.5700, 126.9820);
      final end = makePoint(600, 37.5750, 126.9850);

      final original = SessionResult(
        id: 'result-1',
        userId: 'user-1',
        activityType: ActivityType.riding,
        startedAt: baseTime,
        endedAt: baseTime.add(const Duration(minutes: 10)),
        elapsedDuration: const Duration(minutes: 10),
        movingDuration: const Duration(minutes: 9),
        distanceInMeters: 4200.0,
        caloriesBurned: 180,
        averageSpeedKmh: 25.2,
        startLocation: start,
        waypoint: waypoint,
        endLocation: end,
        sketchComposition: const SketchComposition(
          parts: {},
          tintColors: {SketchSlot.costume: 0xFFDD4814},
        ),
        missions: const [
          MissionInstance(
            id: 'm1',
            sessionId: 'result-1',
            missionTemplateId: 'riding_distance',
            axis: MissionAxis.distance,
            currentValue: 4.2,
            achievedTier: 1,
          ),
        ],
        routePolyline: 'abcd',
        resultSketchImageUrl: 'https://example.com/sketch.png',
        secretMemo: '기분 좋은 라이딩',
        isShared: true,
        locationTags: const ['중구', '종로구', '성북구'],
        syncStatus: SyncStatus.synced,
        createdAt: baseTime.add(const Duration(minutes: 10)),
      );

      final restored = SessionResult.fromMap(original.toMap());

      expect(restored.id, original.id);
      expect(restored.userId, original.userId);
      expect(restored.activityType, ActivityType.riding);
      expect(restored.distanceInKm, closeTo(4.2, 1e-6));
      expect(restored.averageSpeedKmh, 25.2);
      expect(restored.missions.length, 1);
      expect(
        restored.sketchComposition.tintColors[SketchSlot.costume],
        0xFFDD4814,
      );
      expect(restored.isShared, isTrue);
      expect(restored.isDeleted, isFalse);

      final clearedMemo = restored.copyWith(
        secretMemo: () => null,
        deletedAt: () => baseTime,
      );
      expect(clearedMemo.secretMemo, isNull);
      expect(clearedMemo.isDeleted, isTrue);
    });
  });
}
