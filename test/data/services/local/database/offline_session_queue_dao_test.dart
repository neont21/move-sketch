import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:move_sketch/data/services/local/database/app_database.dart';
import 'package:move_sketch/data/services/local/database/daos/offline_session_queue_dao.dart';
import 'package:move_sketch/domain/models/enums/sync_status.dart';

void main() {
  late AppDatabase database;
  late OfflineSessionQueueDao queueDao;
  final baseTime = DateTime(2026, 6, 1, 9, 0);

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    queueDao = database.offlineSessionQueueDao;
  });

  tearDown(() async {
    await database.close();
  });

  OfflineSessionQueueTableCompanion makeQueueItem({
    required String id,
    String userId = 'user-1',
    DateTime? createdAt,
    SyncStatus status = SyncStatus.syncFailed,
  }) {
    return OfflineSessionQueueTableCompanion.insert(
      id: id,
      userId: userId,
      sessionResultJson: '{"id":"$id"}',
      sketchImagePath: '/tmp/$id.png',
      createdAt: createdAt ?? baseTime,
      syncStatus: status,
    );
  }

  group('OfflineSessionQueueDao', () {
    test(
      'getPendingSessions()는 synced 항목과 타 사용자를 제외하고 createdAt 오름차순으로 반환한다',
      () async {
        await queueDao.enqueueSession(
          makeQueueItem(
            id: 's2',
            createdAt: baseTime.add(const Duration(minutes: 10)),
          ),
        );
        await queueDao.enqueueSession(
          makeQueueItem(id: 's1', createdAt: baseTime),
        );
        await queueDao.enqueueSession(
          makeQueueItem(
            id: 's3-synced',
            createdAt: baseTime.add(const Duration(minutes: 20)),
            status: SyncStatus.synced,
          ),
        );
        await queueDao.enqueueSession(
          makeQueueItem(id: 'other-user', userId: 'user-2'),
        );

        final pending = await queueDao.getPendingSessions('user-1');

        expect(pending.map((item) => item.id).toList(), ['s1', 's2']);
      },
    );

    test(
      'updateSyncStatus()는 incrementRetry=true일 때 retryCount를 1씩 증가시킨다',
      () async {
        await queueDao.enqueueSession(makeQueueItem(id: 's1'));

        await queueDao.updateSyncStatus(
          sessionId: 's1',
          status: SyncStatus.syncing,
          incrementRetry: false,
        );
        final afterSyncing = await queueDao.getQueueItemById('s1');
        expect(afterSyncing?.syncStatus, SyncStatus.syncing);
        expect(afterSyncing?.retryCount, 0);

        final attemptTime = baseTime.add(const Duration(minutes: 1));
        await queueDao.updateSyncStatus(
          sessionId: 's1',
          status: SyncStatus.syncFailed,
          lastAttemptedAt: attemptTime,
          errorMessage: 'timeout',
          incrementRetry: true,
        );
        final afterFirstFail = await queueDao.getQueueItemById('s1');
        expect(afterFirstFail?.syncStatus, SyncStatus.syncFailed);
        expect(afterFirstFail?.retryCount, 1);
        expect(afterFirstFail?.errorMessage, 'timeout');
      },
    );

    test('watchPendingCount()는 큐 삽입·상태 변경·삭제에 따라 실시간 건수를 방출한다', () async {
      final stream = queueDao.watchPendingCount('user-1');

      final expectation = expectLater(
        stream,
        emitsInOrder([0, 1, 2, 1, 0]),
      );

      await Future<void>.delayed(const Duration(milliseconds: 10));
      await queueDao.enqueueSession(makeQueueItem(id: 's1'));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await queueDao.enqueueSession(makeQueueItem(id: 's2'));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await queueDao.updateSyncStatus(
        sessionId: 's1',
        status: SyncStatus.synced,
      );
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await queueDao.deleteQueueItem('s2');

      await expectation;
    });
  });
}
