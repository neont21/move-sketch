import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:move_sketch/data/services/local/database/app_database.dart';
import 'package:move_sketch/data/services/local/database/daos/session_dao.dart';
import 'package:move_sketch/domain/models/enums/activity_type.dart';
import 'package:move_sketch/domain/models/enums/mission_axis.dart';
import 'package:move_sketch/domain/models/enums/session_status.dart';

void main() {
  late AppDatabase database;
  late SessionDao sessionDao;
  final baseTime = DateTime(2026, 6, 1, 9, 0);

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    sessionDao = database.sessionDao;
  });

  tearDown(() async {
    await database.close();
  });

  TrackingSessionsTableCompanion makeSession({
    required String id,
    SessionStatus status = SessionStatus.active,
    DateTime? startedAt,
  }) {
    return TrackingSessionsTableCompanion.insert(
      id: id,
      userId: 'user-1',
      activityType: ActivityType.jogging,
      status: status,
      startedAt: startedAt ?? baseTime,
    );
  }

  MissionInstancesTableCompanion makeMission({
    required String id,
    required String sessionId,
  }) {
    return MissionInstancesTableCompanion.insert(
      id: id,
      sessionId: sessionId,
      missionTemplateId: 'jogging_distance',
      axis: MissionAxis.distance,
    );
  }

  group('SessionDao', () {
    test('startSession()은 기존 미완료 세션만 정리하고 completed 세션은 보존한다', () async {
      await sessionDao.startSession(
        session: makeSession(
          id: 'completed-1',
          status: SessionStatus.completed,
        ),
        missions: const [],
      );
      await sessionDao.startSession(
        session: makeSession(
          id: 'stale-paused',
          status: SessionStatus.pausedAuto,
        ),
        missions: [makeMission(id: 'm-stale', sessionId: 'stale-paused')],
      );

      await sessionDao.startSession(
        session: makeSession(
          id: 'new-active',
          status: SessionStatus.active,
          startedAt: baseTime.add(const Duration(minutes: 5)),
        ),
        missions: [makeMission(id: 'm-new', sessionId: 'new-active')],
      );

      expect(await sessionDao.getSessionById('completed-1'), isNotNull);
      expect(await sessionDao.getSessionById('stale-paused'), isNull);
      expect(await sessionDao.getMissions('stale-paused'), isEmpty);

      final active = await sessionDao.getActiveSession();
      expect(active?.id, 'new-active');
      expect((await sessionDao.getMissions('new-active')).length, 1);
    });

    test('insertPoint()와 getPoints()는 sequenceId 삽입 오름차순으로 좌표를 반환한다', () async {
      await sessionDao.startSession(
        session: makeSession(id: 's1'),
        missions: const [],
      );

      await sessionDao.insertPoint(
        LocationPointsTableCompanion.insert(
          sessionId: 's1',
          latitude: 37.5665,
          longitude: 126.9780,
          timestamp: baseTime,
        ),
      );
      await sessionDao.insertPoint(
        LocationPointsTableCompanion.insert(
          sessionId: 's1',
          latitude: 37.5670,
          longitude: 126.9790,
          timestamp: baseTime.add(const Duration(seconds: 5)),
        ),
      );

      final points = await sessionDao.getPoints('s1');
      expect(points.length, 2);
      expect(points[0].latitude, 37.5665);
      expect(points[1].latitude, 37.5670);
      expect(points[0].sequenceId, lessThan(points[1].sequenceId));
    });

    test(
      'updateSessionProgress(), updateMissionProgress(), updateSessionStatus()가 정상 반영된다',
      () async {
        await sessionDao.startSession(
          session: makeSession(id: 's1'),
          missions: [makeMission(id: 'm1', sessionId: 's1')],
        );

        await sessionDao.updateSessionProgress(
          sessionId: 's1',
          elapsedSeconds: 300,
          movingSeconds: 280,
          distance: 1250.5,
          calories: 85,
          pace: 240,
        );
        await sessionDao.updateMissionProgress(
          const MissionInstancesTableCompanion(
            id: Value('m1'),
            currentValue: Value(1.25),
            achievedTier: Value(1),
            partId: Value('costume_1'),
          ),
        );
        await sessionDao.updateSessionStatus(
          sessionId: 's1',
          status: SessionStatus.pausedManual,
        );

        final session = await sessionDao.getSessionById('s1');
        final mission = (await sessionDao.getMissions('s1')).single;

        expect(session?.status, SessionStatus.pausedManual);
        expect(session?.elapsedDurationSeconds, 300);
        expect(session?.movingDurationSeconds, 280);
        expect(session?.distanceInMeters, 1250.5);
        expect(session?.averagePaceInSeconds, 240);
        expect(mission.currentValue, 1.25);
        expect(mission.achievedTier, 1);
        expect(mission.partId, 'costume_1');
      },
    );

    test('deleteSession() 호출 시 외래키 CASCADE로 하위 좌표 및 미션이 함께 삭제된다', () async {
      await sessionDao.startSession(
        session: makeSession(id: 's1'),
        missions: [makeMission(id: 'm1', sessionId: 's1')],
      );
      await sessionDao.insertPoint(
        LocationPointsTableCompanion.insert(
          sessionId: 's1',
          latitude: 37.5665,
          longitude: 126.9780,
          timestamp: baseTime,
        ),
      );

      await sessionDao.deleteSession('s1');

      expect(await sessionDao.getSessionById('s1'), isNull);
      expect(await sessionDao.getPoints('s1'), isEmpty);
      expect(await sessionDao.getMissions('s1'), isEmpty);
    });
  });
}
