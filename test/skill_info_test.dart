import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:misora_note/core/db/database.dart';
import 'package:misora_note/core/db/model.dart';
import 'package:misora_note/features/component/base.dart';
import 'package:misora_note/features/component/skill/skill_info.dart';
import 'package:misora_note/features/component/skill/skill_text.dart';
import 'package:misora_note/features/component/skill/skill_type.dart';
import 'package:misora_note/l10n/app_localizations.dart';
import 'package:misora_note/l10n/app_localizations_zh.dart';

void main() {
  test('keeps database action numbers and follows nested skill conditions', () {
    final info = SingleSkillInfo(
      skill: const SkillDataData(
        skillId: 10,
        name: '',
        skillType: 1,
        skillAreaWidth: 0,
        skillCastTime: 0,
        action1: 1001,
        action2: 1003,
        action3: 1005,
        action4: 1007,
        action5: 1009,
        action6: 1011,
        action7: 0,
        action8: 0,
        action9: 0,
        action10: 0,
        actionDepend1: 0,
        actionDepend2: 0,
        actionDepend3: 1003,
        actionDepend4: 0,
        actionDepend5: 0,
        actionDepend6: 1009,
        actionDepend7: 0,
        actionDepend8: 0,
        actionDepend9: 0,
        actionDepend10: 0,
      ),
      actions: [
        _action(
          1001,
          SkillActionType.ifStatus,
          detail1: 50,
          detail2: 1003,
          detail3: 1007,
        ),
        _action(1003, SkillActionType.damage),
        _action(
          1005,
          SkillActionType.ifSpStatus,
          detail1: 730,
          detail2: 1009,
          value3: 30,
        ),
        _action(1009, SkillActionType.damage),
        _action(1011, SkillActionType.damage),
      ],
      skillType: SkillTextType.skill1,
      unitType: UnitType.unit,
    );

    final rows = info.getActionDescList(ActionHandler(AppLocalizationsZh()));

    expect(rows.map((row) => row.index), [1, 3, 5, 9, 11]);
    expect(rows[0].conditionPaths, isEmpty);
    expect(rows[1].conditionPaths, [
      [1, 3],
    ]);
    expect(rows[2].conditionPaths, [
      [1, 3, 5],
    ]);
    expect(rows[2].actionDesc, contains('战斗剩余时间 < [30] 秒'));
    expect(rows[3].conditionPaths, [
      [1, 3, 5, 9],
    ]);
    expect(rows[4].conditionPaths, [
      [1, 3, 5, 9, 11],
    ]);
  });

  test('describes new battle effects and uses the right formula units', () {
    final handler = ActionHandler(AppLocalizationsZh());
    final skill = _skillForEffects;
    String describe(SkillActionInfo action) =>
        handler.formatDesc(action, skill, 10, 200);

    expect(
      describe(
        _action(1001, SkillActionType.forceAilmentHit, detail1: 8, value4: 3),
      ),
      contains('『麻痹』强制命中'),
    );
    expect(
      describe(
        _action(
          1001,
          SkillActionType.followUpDamage,
          detail1: 2,
          value1: 25,
          value3: 12,
        ),
      ),
      contains('的魔法伤害'),
    );
    final damageUp = describe(
      _action(
        1001,
        SkillActionType.skillDamageUp,
        detail1: 10,
        value1: 10,
        value2: 0.25,
        value3: 3,
        value4: 0.05,
      ),
    );
    expect(damageUp, contains('连结爆发伤害增加 [12.5%]'));
    expect(damageUp, contains('持续 [3.5]'));

    final cappedTp = describe(
      _action(
        1001,
        SkillActionType.tpHitReduce,
        detail1: 1,
        value1: 30,
        value2: 8,
      ),
    );
    expect(cappedTp, contains('TP 降低量上限'));
    expect(cappedTp, isNot(contains('%')));
    expect(
      describe(
        _action(
          1001,
          SkillActionType.tpHitReduce,
          detail1: 0,
          value1: 0.5,
          value2: 8,
        ),
      ),
      contains('50.0%'),
    );

    final recoveryField = describe(
      _action(
        1001,
        SkillActionType.healField,
        value1: 10,
        value3: 0.25,
        value4: 0.05,
        value5: 4,
      ),
    );
    expect(recoveryField, contains('[160]'));
    final ratioDamage = describe(
      _action(
        1001,
        SkillActionType.rateDamage,
        detail2: 2,
        value1: 40,
        value3: 500,
        value4: 10,
      ),
    );
    expect(ratioDamage, contains('的魔法伤害'));
    expect(ratioDamage, contains('伤害上限 [600]'));
  });

  testWidgets(
    'emphasizes known actions while preserving comparison and formula text',
    (tester) async {
      const text = '计数 < [20] 时使用动作(3)，否则使用动作(7)，系数 <2 × 等级>';
      await tester.pumpWidget(
        const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SkillActionText(
              actionId: 1001,
              tag: '',
              actionDesc: text,
              showCoe: false,
              index: 1,
              unitType: UnitType.unit,
              actionNumbers: {1, 3},
            ),
          ),
        ),
      );

      final description = tester.widget<SelectableText>(
        find.byType(SelectableText),
      );
      final spans = description.textSpan!.children!.whereType<TextSpan>();
      final context = tester.element(find.byType(SkillActionText));

      expect(
        spans.singleWhere((span) => span.text == '动作(3)').style!.fontWeight,
        FontWeight.w700,
      );
      expect(spans.first.text, '计数 < ');
      expect(spans.first.style!.color, Theme.of(context).colorScheme.onSurface);
      expect(
        spans.singleWhere((span) => span.text == '2 × 等级').style!.color,
        const Color(0xFFa24072),
      );
      expect(description.textSpan!.toPlainText(), text);
    },
  );
}

SkillActionInfo _action(
  int id,
  SkillActionType type, {
  int detail1 = 1,
  int detail2 = 0,
  int detail3 = 0,
  double value1 = 0,
  double value2 = 0,
  double value3 = 0,
  double value4 = 0,
  double value5 = 0,
}) => SkillActionInfo(
  actionId: id,
  classId: 0,
  actionType: type.value,
  actionDetail1: detail1,
  actionDetail2: detail2,
  actionDetail3: detail3,
  actionValue1: value1,
  actionValue2: value2,
  actionValue3: value3,
  actionValue4: value4,
  actionValue5: value5,
  actionValue6: 0,
  actionValue7: 0,
  targetAssignment: 0,
  targetArea: 0,
  targetRange: 0,
  targetType: 0,
  targetNumber: 0,
  targetCount: 1,
  description: null,
  levelUpDisp: null,
  ailmentName: '',
  isRfSkill: false,
  isOtherRfSkill: false,
);

const _skillForEffects = SkillDataData(
  skillId: 10,
  name: '',
  skillType: 1,
  skillAreaWidth: 0,
  skillCastTime: 0,
  action1: 1001,
  action2: 0,
  action3: 0,
  action4: 0,
  action5: 0,
  action6: 0,
  action7: 0,
  action8: 0,
  action9: 0,
  action10: 0,
  actionDepend1: 0,
  actionDepend2: 0,
  actionDepend3: 0,
  actionDepend4: 0,
  actionDepend5: 0,
  actionDepend6: 0,
  actionDepend7: 0,
  actionDepend8: 0,
  actionDepend9: 0,
  actionDepend10: 0,
);
