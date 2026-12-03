import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:move_sketch/data/services/local/database/app_database.dart';
import 'package:move_sketch/data/services/local/database/daos/exploration_dao.dart';

void main() {
  late AppDatabase database;
  late ExplorationDao explorationDao;
  final firstTime = DateTime(2026, 6, 1, 9, 0);
  final secondTime = DateTime(2026, 6, 2, 9, 0);

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    explorationDao = database.explorationDao;
  });

  tearDown(() async {
    await database.close();
  });

  group('ExplorationDao', () {
    test('upsertVisitedGeohashes()는 사용자별 고유 Geohash 집합과 개수를 저장·조회한다', () async {
      await explorationDao.upsertVisitedGeohashes(
        userId: 'user-1',
        geohashes: const ['wydm9q11', 'wydm9q12'],
        visitedAt: firstTime,
      );
      await explorationDao.upsertVisitedGeohashes(
        userId: 'user-2',
        geohashes: const ['wydm9q99'],
        visitedAt: firstTime,
      );

      expect(await explorationDao.getVisitedGeohashSet('user-1'), {
        'wydm9q11',
        'wydm9q12',
      });
      expect(await explorationDao.getVisitedGeohashCount('user-1'), 2);
      expect(await explorationDao.getVisitedGeohashCount('user-2'), 1);
    });

    test(
      '동일 Geohash 재방문 시 행 개수는 유지하고 visitCount를 1 증가시키며 lastVisitedAt을 갱신한다',
      () async {
        await explorationDao.upsertVisitedGeohashes(
          userId: 'user-1',
          geohashes: const ['wydm9q11'],
          visitedAt: firstTime,
        );
        await explorationDao.upsertVisitedGeohashes(
          userId: 'user-1',
          geohashes: const ['wydm9q11', 'wydm9q13'],
          visitedAt: secondTime,
        );

        expect(await explorationDao.getVisitedGeohashCount('user-1'), 2);

        final rows = await database
            .select(database.visitedGeohashesTable)
            .get();
        final revisitedRow = rows.firstWhere(
          (row) => row.geohash == 'wydm9q11',
        );
        expect(revisitedRow.visitCount, 2);
        expect(revisitedRow.firstVisitedAt, firstTime);
        expect(revisitedRow.lastVisitedAt, secondTime);
      },
    );
  });
}
