import 'package:flutter_test/flutter_test.dart';
import 'package:move_sketch/domain/models/enums/activity_type.dart';
import 'package:move_sketch/domain/models/enums/character_type.dart';
import 'package:move_sketch/domain/models/enums/mission_axis.dart';
import 'package:move_sketch/domain/models/enums/sketch_slot.dart';
import 'package:move_sketch/domain/models/fixed/mission_template.dart';
import 'package:move_sketch/domain/models/fixed/sketch_parts_catalog.dart';
import 'package:move_sketch/domain/models/session/mission_instance.dart';
import 'package:move_sketch/domain/use_cases/session/compose_sketch_use_case.dart';

void main() {
  const useCase = ComposeSketchUseCase();

  group('ComposeSketchUseCase', () {
    test('미션이 없으면 선택한 캐릭터와 기본 배경·표정 파츠로 조합한다', () {
      final composition = useCase.execute(
        missions: const [],
        character: CharacterType.cat,
      );

      expect(
        composition.parts[SketchSlot.character]?.id,
        CharacterType.cat.toSketchPart().id,
      );
      expect(
        composition.parts[SketchSlot.background],
        SketchPartsCatalog.defaultBackground,
      );
      expect(
        composition.parts[SketchSlot.expression],
        SketchPartsCatalog.defaultExpression,
      );
      expect(composition.tintColors, isEmpty);
    });

    test('달성한 미션의 partId가 있으면 해당 파츠를 장착하고 틴트 지원 슬롯에 색상을 부여한다', () {
      final costumePart = SketchPartsCatalog.getPartForSlotAndTier(
        slot: SketchSlot.costume,
        tier: 1,
        activityType: ActivityType.jogging,
      )!;
      final mission = MissionInstance(
        id: 'm1',
        sessionId: 's1',
        missionTemplateId: 'jogging_distance',
        axis: MissionAxis.distance,
        achievedTier: 1,
        partId: costumePart.id,
      );

      final composition = useCase.execute(
        missions: [mission],
        character: CharacterType.bear,
      );

      expect(composition.parts[SketchSlot.costume]?.id, costumePart.id);
      if (costumePart.supportsTint) {
        expect(composition.tintColors[SketchSlot.costume], isNotNull);
      }
    });

    test('partId가 누락되었더라도 achievedTier > 0이면 템플릿과 티어로 카탈로그에서 파츠를 보충한다', () {
      final template = MissionTemplate.defaultTemplates.firstWhere(
        (item) => item.activityType == ActivityType.jogging,
      );
      final mission = MissionInstance(
        id: 'm2',
        sessionId: 's1',
        missionTemplateId: template.id,
        axis: template.axis,
        achievedTier: 2,
        partId: null,
      );

      final composition = useCase.execute(
        missions: [mission],
        character: CharacterType.panda,
      );

      expect(composition.parts[template.partsSlot], isNotNull);
      expect(composition.parts[template.partsSlot]?.tier, 2);
    });
  });
}
