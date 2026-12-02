import 'package:drift/drift.dart';

class UnitProfile extends Table {
  @override
  String get tableName => 'unit_profile';
  @override
  Set<Column> get primaryKey => {unitId};

  IntColumn get unitId => integer().named('unit_id')();
  TextColumn get unitName => text().named('unit_name')();
  TextColumn get age => text().named('age').nullable()();
  TextColumn get guild => text().named('guild').nullable()();
  TextColumn get race => text().named("race").nullable()();
  TextColumn get height => text().named("height").nullable()();
  TextColumn get weight => text().named("weight").nullable()();
  TextColumn get birthMonth => text().named("birth_month").nullable()();
  TextColumn get birthDay => text().named("birth_day").nullable()();
  TextColumn get bloodType => text().named("blood_type").nullable()();
  TextColumn get favorite => text().named("favorite").nullable()();
  TextColumn get voice => text().named("voice").nullable()();
  IntColumn get voiceId => integer().named("voice_id").nullable()();
  TextColumn get catchCopy => text().named("catch_copy").nullable()();
  TextColumn get selfText => text().named("self_text").nullable()();
  TextColumn get guildId => text().named("guild_id").nullable()();
}

class RedeemUnit extends Table {
  @override
  String get tableName => 'redeem_unit';

  IntColumn get id => integer().named('id').autoIncrement()();
  IntColumn get unitId => integer().named('unit_id')();
  IntColumn get slotId => integer().named('slot_id')();
  IntColumn get conditionCategory => integer().named('condition_category')();
  IntColumn get conditionId => integer().named('condition_id')();
  TextColumn get consumeNum => text().named('consume_num')();
}

class UnitData extends Table {
  @override
  String get tableName => "unit_data";
  @override
  Set<Column> get primaryKey => {unitId};

  IntColumn get unitId => integer().named("unit_id")();
  TextColumn get unitName => text().named("unit_name")();
  TextColumn get kana => text().named("kana").nullable()();
  IntColumn get prefabId => integer().named("prefab_id").nullable()();
  IntColumn get prefabIdBattle =>
      integer().named("prefab_id_battle").nullable()();
  IntColumn get isLimited => integer().named("is_limited").nullable()();
  IntColumn get rarity => integer().named("rarity").nullable()();
  IntColumn get motionType => integer().named("motion_type").nullable()();
  IntColumn get seType => integer().named("se_type").nullable()();
  IntColumn get moveSpeed => integer().named("move_speed").nullable()();
  IntColumn get searchAreaWidth =>
      integer().named("search_area_width").nullable()();
  IntColumn get atkType => integer().named("atk_type").nullable()();
  RealColumn get normalAtkCastTime =>
      real().named("normal_atk_cast_time").nullable()();
  IntColumn get cutin1 => integer().named("cutin_1").nullable()();
  IntColumn get cutin2 => integer().named("cutin_2").nullable()();
  IntColumn get cutin1Star6 => integer().named("cutin1_star6").nullable()();
  IntColumn get cutin2Star6 => integer().named("cutin2_star6").nullable()();
  IntColumn get guildId => integer().named("guild_id").nullable()();
  IntColumn get exskillDisplay =>
      integer().named("exskill_display").nullable()();
  TextColumn get comment => text().named("comment").nullable()();
  IntColumn get onlyDispOwned =>
      integer().named("only_disp_owned").nullable()();
  TextColumn get startTime => text().named("start_time").nullable()();
  TextColumn get endTime => text().named("end_time").nullable()();
  IntColumn get originalUnitId =>
      integer().named("original_unit_id").nullable()();
}

class UniqueEquipmentEnhanceData extends Table {
  @override
  String get tableName => "unique_equipment_enhance_data";
  @override
  Set<Column> get primaryKey => {equipSlot, enhanceLevel};
  IntColumn get equipSlot => integer().named("equip_slot")();
  IntColumn get enhanceLevel => integer().named("enhance_level")();
  IntColumn get neededPoint => integer().named("needed_point").nullable()();
  IntColumn get totalPoint => integer().named("total_point").nullable()();
  IntColumn get neededMana => integer().named("needed_mana").nullable()();
  IntColumn get rank => integer().named("rank").nullable()();
}

class ActualUnitBackground extends Table {
  @override
  String get tableName => "actual_unit_background";
  @override
  Set<Column> get primaryKey => {unitId};
  IntColumn get unitId => integer().named("unit_id")();
  TextColumn get unitName => text().named("unit_name").nullable()();
  IntColumn get bgId => integer().named("bg_id").nullable()();
  IntColumn get faceType => integer().named("face_type").nullable()();
}

class Rarity6QuestData extends Table {
  @override
  String get tableName => 'rarity_6_quest_data';
  @override
  Set<Column> get primaryKey => {unitId};

  IntColumn get rarity6QuestId => integer().named('rarity_6_quest_id')();
  IntColumn get unitId => integer().named('unit_id')();
  TextColumn get questName => text().named('quest_name')();
  IntColumn get limitTime => integer().named('limit_time')();
  IntColumn get recommendedLevel => integer().named('recommended_level')();
  IntColumn get rewardGroupId => integer().named('reward_group_id')();
  IntColumn get treasureType => integer().named('treasure_type')();

  IntColumn get rewardImage1 => integer().named('reward_image_1')();
  IntColumn get rewardCount1 => integer().named('reward_count_1')();
  IntColumn get rewardImage2 => integer().named('reward_image_2')();
  IntColumn get rewardCount2 => integer().named('reward_count_2')();
  IntColumn get rewardImage3 => integer().named('reward_image_3')();
  IntColumn get rewardCount3 => integer().named('reward_count_3')();
  IntColumn get rewardImage4 => integer().named('reward_image_4')();
  IntColumn get rewardCount4 => integer().named('reward_count_4')();
  IntColumn get rewardImage5 => integer().named('reward_image_5')();
  IntColumn get rewardCount5 => integer().named('reward_count_5')();

  IntColumn get background => integer().named('background')();
  IntColumn get bgPosition => integer().named('bg_position')();
  IntColumn get waveGroupId => integer().named('wave_group_id')();

  IntColumn get enemyPositionX1 => integer().named('enemy_position_x_1')();
  IntColumn get enemyLocalPositionY1 =>
      integer().named('enemy_local_position_y_1')();
  RealColumn get enemySize1 => real().named('enemy_size_1')();

  IntColumn get enemyPositionX2 => integer().named('enemy_position_x_2')();
  IntColumn get enemyLocalPositionY2 =>
      integer().named('enemy_local_position_y_2')();
  RealColumn get enemySize2 => real().named('enemy_size_2')();

  IntColumn get enemyPositionX3 => integer().named('enemy_position_x_3')();
  IntColumn get enemyLocalPositionY3 =>
      integer().named('enemy_local_position_y_3')();
  RealColumn get enemySize3 => real().named('enemy_size_3')();

  IntColumn get enemyPositionX4 => integer().named('enemy_position_x_4')();
  IntColumn get enemyLocalPositionY4 =>
      integer().named('enemy_local_position_y_4')();
  RealColumn get enemySize4 => real().named('enemy_size_4')();

  IntColumn get enemyPositionX5 => integer().named('enemy_position_x_5')();
  IntColumn get enemyLocalPositionY5 =>
      integer().named('enemy_local_position_y_5')();
  RealColumn get enemySize5 => real().named('enemy_size_5')();

  TextColumn get waveBgm => text().named('wave_bgm')();
}

class SkillData extends Table {
  @override
  String get tableName => 'skill_data';
  @override
  Set<Column> get primaryKey => {skillId};

  IntColumn get skillId => integer().named('skill_id')();
  TextColumn get name => text().named('name')();
  IntColumn get skillType => integer().named('skill_type')();
  IntColumn get skillAreaWidth => integer().named('skill_area_width')();
  RealColumn get skillCastTime => real().named('skill_cast_time')();
  RealColumn get bossUbCoolTime =>
      real().named('boss_ub_cool_time').nullable()();
  IntColumn get action1 => integer().named('action_1')();
  IntColumn get action2 => integer().named('action_2')();
  IntColumn get action3 => integer().named('action_3')();
  IntColumn get action4 => integer().named('action_4')();
  IntColumn get action5 => integer().named('action_5')();
  IntColumn get action6 => integer().named('action_6')();
  IntColumn get action7 => integer().named('action_7')();
  IntColumn get action8 => integer().named('action_8')();
  IntColumn get action9 => integer().named('action_9')();
  IntColumn get action10 => integer().named('action_10')();
  IntColumn get action11 => integer().named('action_11').nullable()();
  IntColumn get action12 => integer().named('action_12').nullable()();
  IntColumn get action13 => integer().named('action_13').nullable()();
  IntColumn get action14 => integer().named('action_14').nullable()();
  IntColumn get action15 => integer().named('action_15').nullable()();
  IntColumn get action16 => integer().named('action_16').nullable()();
  IntColumn get action17 => integer().named('action_17').nullable()();
  IntColumn get action18 => integer().named('action_18').nullable()();
  IntColumn get action19 => integer().named('action_19').nullable()();
  IntColumn get action20 => integer().named('action_20').nullable()();

  IntColumn get actionDepend1 => integer().named('depend_action_1')();
  IntColumn get actionDepend2 => integer().named('depend_action_2')();
  IntColumn get actionDepend3 => integer().named('depend_action_3')();
  IntColumn get actionDepend4 => integer().named('depend_action_4')();
  IntColumn get actionDepend5 => integer().named('depend_action_5')();
  IntColumn get actionDepend6 => integer().named('depend_action_6')();
  IntColumn get actionDepend7 => integer().named('depend_action_7')();
  IntColumn get actionDepend8 => integer().named('depend_action_8')();
  IntColumn get actionDepend9 => integer().named('depend_action_9')();
  IntColumn get actionDepend10 => integer().named('depend_action_10')();
  IntColumn get actionDepend11 =>
      integer().named('depend_action_11').nullable()();
  IntColumn get actionDepend12 =>
      integer().named('depend_action_12').nullable()();
  IntColumn get actionDepend13 =>
      integer().named('depend_action_13').nullable()();
  IntColumn get actionDepend14 =>
      integer().named('depend_action_14').nullable()();
  IntColumn get actionDepend15 =>
      integer().named('depend_action_15').nullable()();
  IntColumn get actionDepend16 =>
      integer().named('depend_action_16').nullable()();
  IntColumn get actionDepend17 =>
      integer().named('depend_action_17').nullable()();
  IntColumn get actionDepend18 =>
      integer().named('depend_action_18').nullable()();
  IntColumn get actionDepend19 =>
      integer().named('depend_action_19').nullable()();
  IntColumn get actionDepend20 =>
      integer().named('depend_action_20').nullable()();

  TextColumn get description => text().named('description').nullable()();
  IntColumn get iconType => integer().named('icon_type').nullable()();
}

class UnitSkillData extends Table {
  @override
  String get tableName => "unit_skill_data";
  @override
  Set<Column> get primaryKey => {unitId};
  IntColumn get unitId => integer().named("unit_id")();

  IntColumn get unionBurst => integer().named("union_burst")();
  IntColumn get spUnionBurst => integer().named("sp_union_burst")();
  IntColumn get unionBurstEvolution =>
      integer().named("union_burst_evolution").nullable()();
  // 主技能 (Main Skills)
  IntColumn get mainSkill1 => integer().named("main_skill_1")();
  IntColumn get mainSkill2 => integer().named("main_skill_2")();
  IntColumn get mainSkill3 => integer().named("main_skill_3")();
  IntColumn get mainSkill4 => integer().named("main_skill_4")();
  IntColumn get mainSkill5 => integer().named("main_skill_5")();
  IntColumn get mainSkill6 => integer().named("main_skill_6")();
  IntColumn get mainSkill7 => integer().named("main_skill_7")();
  IntColumn get mainSkill8 => integer().named("main_skill_8")();
  IntColumn get mainSkill9 => integer().named("main_skill_9")();
  IntColumn get mainSkill10 => integer().named("main_skill_10")();
  // 主技能进化 (Main Skill Evolutions)
  IntColumn get mainSkillEvolution1 =>
      integer().named("main_skill_evolution_1").nullable()();
  IntColumn get mainSkillRevolution1 =>
      integer().named("main_skill_revolution_1").nullable()();
  IntColumn get mainSkillEvolution2 =>
      integer().named("main_skill_evolution_2").nullable()();
  IntColumn get mainSkillRevolution2 =>
      integer().named("main_skill_revolution_2").nullable()();
  // EX 技能 (EX Skills)
  IntColumn get exSkill1 => integer().named("ex_skill_1")();
  IntColumn get exSkill2 => integer().named("ex_skill_2")();
  IntColumn get exSkill3 => integer().named("ex_skill_3")();
  IntColumn get exSkill4 => integer().named("ex_skill_4")();
  IntColumn get exSkill5 => integer().named("ex_skill_5")();
  // EX 技能进化 (EX Skill Evolutions)
  IntColumn get exSkillEvolution1 =>
      integer().named("ex_skill_evolution_1").nullable()();
  IntColumn get exSkillEvolution2 =>
      integer().named("ex_skill_evolution_2").nullable()();
  IntColumn get exSkillEvolution3 =>
      integer().named("ex_skill_evolution_3").nullable()();
  IntColumn get exSkillEvolution4 =>
      integer().named("ex_skill_evolution_4").nullable()();
  IntColumn get exSkillEvolution5 =>
      integer().named("ex_skill_evolution_5").nullable()();
  // SP 技能 (Special Skills)
  IntColumn get spSkill1 => integer().named("sp_skill_1")();
  IntColumn get spSkill2 => integer().named("sp_skill_2")();
  IntColumn get spSkill3 => integer().named("sp_skill_3")();
  IntColumn get spSkill4 => integer().named("sp_skill_4")();
  IntColumn get spSkill5 => integer().named("sp_skill_5")();
  // SP 技能进化 (Special Skill Evolutions)
  IntColumn get spSkillEvolution1 =>
      integer().named("sp_skill_evolution_1").nullable()();
  IntColumn get spSkillRevolution1 =>
      integer().named("sp_skill_revolution_1").nullable()();
  IntColumn get spSkillEvolution2 =>
      integer().named("sp_skill_evolution_2").nullable()();
  IntColumn get spSkillRevolution2 =>
      integer().named("sp_skill_revolution_2").nullable()();
}

class SkillAction extends Table {
  @override
  String get tableName => "skill_action";
  @override
  Set<Column> get primaryKey => {actionId};

  IntColumn get actionId => integer().named("action_id")();
  IntColumn get classId => integer().named("class_id")();
  IntColumn get actionType => integer().named("action_type")();
  IntColumn get actionDetail1 => integer().named("action_detail_1")();
  IntColumn get actionDetail2 => integer().named("action_detail_2")();
  IntColumn get actionDetail3 => integer().named("action_detail_3")();

  RealColumn get actionValue1 => real().named("action_value_1")();
  RealColumn get actionValue2 => real().named("action_value_2")();
  RealColumn get actionValue3 => real().named("action_value_3")();
  RealColumn get actionValue4 => real().named("action_value_4")();
  RealColumn get actionValue5 => real().named("action_value_5")();
  RealColumn get actionValue6 => real().named("action_value_6")();
  RealColumn get actionValue7 => real().named("action_value_7")();

  IntColumn get targetAssignment => integer().named("target_assignment")();
  IntColumn get targetArea => integer().named("target_area")();
  IntColumn get targetRange => integer().named("target_range")();
  IntColumn get targetType => integer().named("target_type")();
  IntColumn get targetNumber => integer().named("target_number")();
  IntColumn get targetCount => integer().named("target_count")();

  TextColumn get description => text().named("description").nullable()();
  TextColumn get levelUpDisp => text().named("level_up_disp").nullable()();
}

class AilmentData extends Table {
  @override
  String get tableName => "ailment_data";
  @override
  Set<Column> get primaryKey => {ailmentId};

  IntColumn get ailmentId => integer().named("ailment_id")();
  IntColumn get ailmentAction => integer().named("ailment_action")();
  IntColumn get ailmentDetail1 => integer().named("ailment_detail_1")();
  TextColumn get ailmentName => text().named("ailment_name").nullable()();
}

class UnitAttackPattern extends Table {
  @override
  String get tableName => "unit_attack_pattern";
  @override
  Set<Column> get primaryKey => {patternId};

  IntColumn get patternId => integer().named("pattern_id")();
  IntColumn get unitId => integer().named("unit_id")();
  IntColumn get loopStart => integer().named("loop_start").nullable()();
  IntColumn get loopEnd => integer().named("loop_end").nullable()();

  IntColumn get atkPattern1 => integer().named("atk_pattern_1").nullable()();
  IntColumn get atkPattern2 => integer().named("atk_pattern_2").nullable()();
  IntColumn get atkPattern3 => integer().named("atk_pattern_3").nullable()();
  IntColumn get atkPattern4 => integer().named("atk_pattern_4").nullable()();
  IntColumn get atkPattern5 => integer().named("atk_pattern_5").nullable()();
  IntColumn get atkPattern6 => integer().named("atk_pattern_6").nullable()();
  IntColumn get atkPattern7 => integer().named("atk_pattern_7").nullable()();
  IntColumn get atkPattern8 => integer().named("atk_pattern_8").nullable()();
  IntColumn get atkPattern9 => integer().named("atk_pattern_9").nullable()();
  IntColumn get atkPattern10 => integer().named("atk_pattern_10").nullable()();
  IntColumn get atkPattern11 => integer().named("atk_pattern_11").nullable()();
  IntColumn get atkPattern12 => integer().named("atk_pattern_12").nullable()();
  IntColumn get atkPattern13 => integer().named("atk_pattern_13").nullable()();
  IntColumn get atkPattern14 => integer().named("atk_pattern_14").nullable()();
  IntColumn get atkPattern15 => integer().named("atk_pattern_15").nullable()();
  IntColumn get atkPattern16 => integer().named("atk_pattern_16").nullable()();
  IntColumn get atkPattern17 => integer().named("atk_pattern_17").nullable()();
  IntColumn get atkPattern18 => integer().named("atk_pattern_18").nullable()();
  IntColumn get atkPattern19 => integer().named("atk_pattern_19").nullable()();
  IntColumn get atkPattern20 => integer().named("atk_pattern_20").nullable()();
}

class SpSkillLabelData extends Table {
  @override
  String get tableName => "spskill_label_data";
  @override
  Set<Column> get primaryKey => {unitId};

  IntColumn get unitId => integer().named("unit_id")();
  TextColumn get normalLabelText =>
      text().named("normal_label_text").nullable()();
  TextColumn get spLabelText => text().named("sp_label_text").nullable()();
}

class UnitSkillDataRF extends Table {
  @override
  String get tableName => "unit_skill_data_rf";
  @override
  Set<Column> get primaryKey => {id};

  IntColumn get id => integer().named("id")();
  IntColumn get skillId => integer().named("skill_id")();
  IntColumn get rfSkillId => integer().named("rf_skill_id")();
  IntColumn get minLv => integer().named("min_lv")();
  IntColumn get maxLv => integer().named("max_lv")();
}

class UnitUniqueEquipment extends Table {
  @override
  String get tableName => "unit_unique_equipment";
  @override
  Set<Column> get primaryKey => {unitId, equipSlot};

  IntColumn get unitId => integer().named("unit_id")();
  IntColumn get equipSlot => integer().named("equip_slot")();
  IntColumn get equipId => integer().named("equip_id")();
}

class CharaIdentity extends Table {
  @override
  String get tableName => 'chara_identity';
  @override
  Set<Column> get primaryKey => {unitId};

  IntColumn get unitId => integer().named('unit_id')();
  IntColumn get charaType => integer().named('chara_type')();
  IntColumn get charaType2 => integer().named('chara_type_2')();
  IntColumn get charaType3 => integer().named('chara_type_3')();
}

class CharaStoryStatus extends Table {
  @override
  String get tableName => 'chara_story_status';
  @override
  Set<Column> get primaryKey => {storyId};

  IntColumn get storyId => integer().named('story_id')();
  TextColumn get unlockStoryName => text().named('unlock_story_name')();
  IntColumn get charaId1 => integer().named('chara_id_1')();
  IntColumn get charaId2 => integer().named('chara_id_2')();
  IntColumn get charaId3 => integer().named('chara_id_3')();
  IntColumn get charaId4 => integer().named('chara_id_4')();
  IntColumn get charaId5 => integer().named('chara_id_5')();
  IntColumn get charaId6 => integer().named('chara_id_6')();
  IntColumn get charaId7 => integer().named('chara_id_7')();
  IntColumn get charaId8 => integer().named('chara_id_8')();
  IntColumn get charaId9 => integer().named('chara_id_9')();
  IntColumn get charaId10 => integer().named('chara_id_10')();
  IntColumn get charaId11 => integer().named('chara_id_11')();
  IntColumn get charaId12 => integer().named('chara_id_12')();
  IntColumn get charaId13 => integer().named('chara_id_13')();
  IntColumn get charaId14 => integer().named('chara_id_14')();
  IntColumn get charaId15 => integer().named('chara_id_15')();
  IntColumn get charaId16 => integer().named('chara_id_16')();
  IntColumn get charaId17 => integer().named('chara_id_17')();
  IntColumn get charaId18 => integer().named('chara_id_18')();
  IntColumn get charaId19 => integer().named('chara_id_19')();
  IntColumn get charaId20 => integer().named('chara_id_20')();
  IntColumn get statusType1 => integer().named('status_type_1')();
  IntColumn get statusRate1 => integer().named('status_rate_1')();
  IntColumn get statusType2 => integer().named('status_type_2')();
  IntColumn get statusRate2 => integer().named('status_rate_2')();
  IntColumn get statusType3 => integer().named('status_type_3')();
  IntColumn get statusRate3 => integer().named('status_rate_3')();
  IntColumn get statusType4 => integer().named('status_type_4')();
  IntColumn get statusRate4 => integer().named('status_rate_4')();
  IntColumn get statusType5 => integer().named('status_type_5')();
  IntColumn get statusRate5 => integer().named('status_rate_5')();
}

class StoryDetail extends Table {
  @override
  String get tableName => 'story_detail';
  @override
  Set<Column> get primaryKey => {storyId};

  IntColumn get storyId => integer().named('story_id')();
  TextColumn get title => text().named('title')();
  TextColumn get subTitle => text().named('sub_title')();
}

class TalentQuestData extends Table {
  @override
  String get tableName => 'talent_quest_data';
  @override
  Set<Column> get primaryKey => {questId};

  IntColumn get questId => integer().named('quest_id')();
  IntColumn get areaId => integer().named('area_id')();
  TextColumn get questName => text().named('quest_name')();
  IntColumn get clearRewardGroup => integer().named('clear_reward_group')();
  IntColumn get waveGroupId1 => integer().named('wave_group_id_1')();
}

class TalentQuestClearReward01 extends Table {
  @override
  String get tableName => 'talent_quest_clear_reward01';
  @override
  Set<Column> get primaryKey => {id};

  IntColumn get id => integer().named('id')();
  IntColumn get rewardGroupId => integer().named('reward_group_id')();
  IntColumn get rewardNum2 => integer().named('reward_num_2')();
  IntColumn get rewardNum3 => integer().named('reward_num_3')();
}

class TalentQuestClearReward02 extends Table {
  @override
  String get tableName => 'talent_quest_clear_reward02';
  @override
  Set<Column> get primaryKey => {id};

  IntColumn get id => integer().named('id')();
  IntColumn get rewardGroupId => integer().named('reward_group_id')();
  IntColumn get rewardNum2 => integer().named('reward_num_2')();
  IntColumn get rewardNum3 => integer().named('reward_num_3')();
}

class TalentQuestClearReward03 extends Table {
  @override
  String get tableName => 'talent_quest_clear_reward03';
  @override
  Set<Column> get primaryKey => {id};

  IntColumn get id => integer().named('id')();
  IntColumn get rewardGroupId => integer().named('reward_group_id')();
  IntColumn get rewardNum2 => integer().named('reward_num_2')();
  IntColumn get rewardNum3 => integer().named('reward_num_3')();
}

class TalentQuestClearReward04 extends Table {
  @override
  String get tableName => 'talent_quest_clear_reward04';
  @override
  Set<Column> get primaryKey => {id};

  IntColumn get id => integer().named('id')();
  IntColumn get rewardGroupId => integer().named('reward_group_id')();
  IntColumn get rewardNum2 => integer().named('reward_num_2')();
  IntColumn get rewardNum3 => integer().named('reward_num_3')();
}

class TalentQuestClearReward05 extends Table {
  @override
  String get tableName => 'talent_quest_clear_reward05';
  @override
  Set<Column> get primaryKey => {id};

  IntColumn get id => integer().named('id')();
  IntColumn get rewardGroupId => integer().named('reward_group_id')();
  IntColumn get rewardNum2 => integer().named('reward_num_2')();
  IntColumn get rewardNum3 => integer().named('reward_num_3')();
}

class TalentQuestWaveGroupData extends Table {
  @override
  String get tableName => 'talent_quest_wave_group_data';
  @override
  Set<Column> get primaryKey => {id};

  IntColumn get id => integer().named('id')();
  IntColumn get waveGroupId => integer().named('wave_group_id')();
  IntColumn get enemyId1 => integer().named('enemy_id_1')();
  IntColumn get enemyId2 => integer().named('enemy_id_2')();
  IntColumn get enemyId3 => integer().named('enemy_id_3')();
  IntColumn get enemyId4 => integer().named('enemy_id_4')();
  IntColumn get enemyId5 => integer().named('enemy_id_5')();
}

class GachaData extends Table {
  @override
  String get tableName => 'gacha_data';
  @override
  Set<Column> get primaryKey => {gachaId};

  IntColumn get gachaId => integer().named('gacha_id')();
  TextColumn get gachaName => text().named('gacha_name')();
  TextColumn get description => text().named('description')();
  IntColumn get exchangeId => integer().named('exchange_id')();
  TextColumn get startTime => text().named('start_time')();
  TextColumn get endTime => text().named('end_time')();
}

class GachaExchangeLineup extends Table {
  @override
  String get tableName => 'gacha_exchange_lineup';
  @override
  Set<Column> get primaryKey => {id};

  IntColumn get id => integer().named('id')();
  IntColumn get exchangeId => integer().named('exchange_id')();
  IntColumn get unitId => integer().named('unit_id')();
  IntColumn get pickupGachaId => integer().named('pickup_gacha_id')();
}

/// Legacy compatibility table. Current JP data uses [UnitUniqueEquipment].
class UnitUniqueEquip extends Table {
  @override
  String get tableName => "unit_unique_equip";
  @override
  Set<Column> get primaryKey => {unitId, equipSlot};

  IntColumn get unitId => integer().named("unit_id")();
  IntColumn get equipSlot => integer().named("equip_slot")();
  IntColumn get equipId => integer().named("equip_id")();
}

class UniqueEquipEnhanceRate extends Table {
  @override
  String get tableName => "unique_equip_enhance_rate";
  @override
  Set<Column> get primaryKey => {id};

  IntColumn get id => integer().named("id")();
  IntColumn get equipmentId => integer().named("equipment_id")();
  IntColumn get minLv => integer().named("min_lv")();
  IntColumn get maxLv => integer().named("max_lv")();
  RealColumn get hp => real().named("hp")();
  RealColumn get atk => real().named("atk")();
  RealColumn get magicStr => real().named("magic_str")();
  RealColumn get def_ => real().named("def")();
  RealColumn get magicDef => real().named("magic_def")();
  RealColumn get physicalCritical => real().named("physical_critical")();
  RealColumn get magicCritical => real().named("magic_critical")();
  RealColumn get waveHpRecovery => real().named("wave_hp_recovery")();
  RealColumn get waveEnergyRecovery => real().named("wave_energy_recovery")();
  RealColumn get dodge => real().named("dodge")();
  RealColumn get physicalPenetrate => real().named("physical_penetrate")();
  RealColumn get magicPenetrate => real().named("magic_penetrate")();
  RealColumn get lifeSteal => real().named("life_steal")();
  RealColumn get hpRecoveryRate => real().named("hp_recovery_rate")();
  RealColumn get energyRecoveryRate => real().named("energy_recovery_rate")();
  RealColumn get energyReduceRate => real().named("energy_reduce_rate")();
  RealColumn get accuracy => real().named("accuracy")();
}

class UniqueEquipmentEnhanceRate extends Table {
  @override
  String get tableName => "unique_equipment_enhance_rate";
  @override
  Set<Column> get primaryKey => {equipmentId};

  IntColumn get equipmentId => integer().named("equipment_id")();
  TextColumn get equipmentName => text().named("equipment_name").nullable()();
  TextColumn get description => text().named("description").nullable()();
  IntColumn get promotionLevel =>
      integer().named("promotion_level").nullable()();
  RealColumn get hp => real().named("hp").nullable()();
  RealColumn get atk => real().named("atk").nullable()();
  RealColumn get magicStr => real().named("magic_str").nullable()();
  RealColumn get def_ => real().named("def").nullable()();
  RealColumn get magicDef => real().named("magic_def").nullable()();
  RealColumn get physicalCritical =>
      real().named("physical_critical").nullable()();
  RealColumn get magicCritical => real().named("magic_critical").nullable()();
  RealColumn get waveHpRecovery =>
      real().named("wave_hp_recovery").nullable()();
  RealColumn get waveEnergyRecovery =>
      real().named("wave_energy_recovery").nullable()();
  RealColumn get dodge => real().named("dodge").nullable()();
  RealColumn get physicalPenetrate =>
      real().named("physical_penetrate").nullable()();
  RealColumn get magicPenetrate => real().named("magic_penetrate").nullable()();
  RealColumn get lifeSteal => real().named("life_steal").nullable()();
  RealColumn get hpRecoveryRate =>
      real().named("hp_recovery_rate").nullable()();
  RealColumn get energyRecoveryRate =>
      real().named("energy_recovery_rate").nullable()();
  RealColumn get energyReduceRate =>
      real().named("energy_reduce_rate").nullable()();
  RealColumn get accuracy => real().named("accuracy").nullable()();
}

class UniqueEquipmentData extends Table {
  @override
  String get tableName => "unique_equipment_data";
  @override
  Set<Column> get primaryKey => {equipmentId};

  IntColumn get equipmentId => integer().named("equipment_id")();
  TextColumn get equipmentName => text().named("equipment_name").nullable()();
  TextColumn get description => text().named("description").nullable()();
  IntColumn get promotionLevel =>
      integer().named("promotion_level").nullable()();
  IntColumn get craftFlg => integer().named("craft_flg").nullable()();
  IntColumn get equipmentEnhancePoint =>
      integer().named("equipment_enhance_point").nullable()();
  IntColumn get salePrice => integer().named("sale_price").nullable()();
  IntColumn get requireLevel => integer().named("require_level").nullable()();
  RealColumn get hp => real().named("hp").nullable()();
  RealColumn get atk => real().named("atk").nullable()();
  RealColumn get magicStr => real().named("magic_str").nullable()();
  RealColumn get def_ => real().named("def").nullable()();
  RealColumn get magicDef => real().named("magic_def").nullable()();
  RealColumn get physicalCritical =>
      real().named("physical_critical").nullable()();
  RealColumn get magicCritical => real().named("magic_critical").nullable()();
  RealColumn get waveHpRecovery =>
      real().named("wave_hp_recovery").nullable()();
  RealColumn get waveEnergyRecovery =>
      real().named("wave_energy_recovery").nullable()();
  RealColumn get dodge => real().named("dodge").nullable()();
  RealColumn get physicalPenetrate =>
      real().named("physical_penetrate").nullable()();
  RealColumn get magicPenetrate => real().named("magic_penetrate").nullable()();
  RealColumn get lifeSteal => real().named("life_steal").nullable()();
  RealColumn get hpRecoveryRate =>
      real().named("hp_recovery_rate").nullable()();
  RealColumn get energyRecoveryRate =>
      real().named("energy_recovery_rate").nullable()();
  RealColumn get energyReduceRate =>
      real().named("energy_reduce_rate").nullable()();
  IntColumn get enableDonation =>
      integer().named("enable_donation").nullable()();
  RealColumn get accuracy => real().named("accuracy").nullable()();
}

class UnlockUnitCondition extends Table {
  @override
  String get tableName => "unlock_unit_condition";
  @override
  Set<Column> get primaryKey => {unitId};

  IntColumn get unitId => integer()(); // 主键
  TextColumn get unitName => text()();
  IntColumn get classId => integer()();
  IntColumn get preUnitId => integer()();

  IntColumn get conditionType_1 => integer()();
  IntColumn get conditionTypeDetail_1 => integer()();
  IntColumn get conditionId_1 => integer()();
  IntColumn get count_1 => integer()();

  IntColumn get conditionType_2 => integer()();
  IntColumn get conditionTypeDetail_2 => integer()();
  IntColumn get conditionId_2 => integer()();
  IntColumn get count_2 => integer()();

  IntColumn get conditionType_3 => integer()();
  IntColumn get conditionTypeDetail_3 => integer()();
  IntColumn get conditionId_3 => integer()();
  IntColumn get count_3 => integer()();

  IntColumn get conditionType_4 => integer()();
  IntColumn get conditionTypeDetail_4 => integer()();
  IntColumn get conditionId_4 => integer()();
  IntColumn get count_4 => integer()();

  IntColumn get conditionType_5 => integer()();
  IntColumn get conditionTypeDetail_5 => integer()();
  IntColumn get conditionId_5 => integer()();
  IntColumn get count_5 => integer()();

  IntColumn get releaseEffectType => integer().nullable()();
}

class UnitTalent extends Table {
  @override
  String get tableName => "unit_talent";
  @override
  Set<Column> get primaryKey => {settingId};

  IntColumn get settingId => integer().named("setting_id")();
  IntColumn get unitId => integer().named("unit_id")();
  IntColumn get talentId => integer().named("talent_id")();
}

class UnitRoleData extends Table {
  @override
  String get tableName => 'unit_role_data';
  @override
  Set<Column> get primaryKey => {unitId};

  IntColumn get unitId => integer().named('unit_id')();
  IntColumn get unitRoleId => integer().named('unit_role_id')();
}

class UnitEnemyData extends Table {
  @override
  String get tableName => "unit_enemy_data";
  @override
  Set<Column> get primaryKey => {unitId};

  IntColumn get unitId => integer().named("unit_id")();
  TextColumn get unitName => text().named("unit_name")();
  IntColumn get prefabId => integer().named("prefab_id")();
  IntColumn get motionType => integer().named("motion_type")();
  IntColumn get seType => integer().named("se_type")();
  IntColumn get moveSpeed => integer().named("move_speed")();
  IntColumn get searchAreaWidth => integer().named("search_area_width")();
  IntColumn get atkType => integer().named("atk_type")();
  RealColumn get normalAtkCastTime => real().named("normal_atk_cast_time")();
  IntColumn get cutin => integer().named("cutin")();
  IntColumn get cutinStar6 => integer().named("cutin_star6")();
  IntColumn get visualChangeFlag => integer().named("visual_change_flag")();
  TextColumn get comment => text().named("comment").nullable()();
}

class EnemyParameter extends Table {
  @override
  String get tableName => "enemy_parameter";
  @override
  Set<Column> get primaryKey => {enemyId};
  IntColumn get enemyId => integer().named("enemy_id")();
  IntColumn get unitId => integer().named("unit_id")();
  TextColumn get name => text().named("name")();
  IntColumn get level => integer().named("level")();
  IntColumn get rarity => integer().named("rarity")();
  IntColumn get promotionLevel => integer().named("promotion_level")();
  IntColumn get hp => integer().named("hp")();
  IntColumn get atk => integer().named("atk")();
  IntColumn get magicStr => integer().named("magic_str")();
  RealColumn get def_ => real().named("def")();
  IntColumn get magicDef => integer().named("magic_def")();
  IntColumn get physicalCritical => integer().named("physical_critical")();
  IntColumn get magicCritical => integer().named("magic_critical")();
  IntColumn get waveHpRecovery => integer().named("wave_hp_recovery")();
  IntColumn get waveEnergyRecovery => integer().named("wave_energy_recovery")();
  IntColumn get dodge => integer().named("dodge")();
  IntColumn get physicalPenetrate => integer().named("physical_penetrate")();
  IntColumn get magicPenetrate => integer().named("magic_penetrate")();
  IntColumn get lifeSteal => integer().named("life_steal")();
  IntColumn get hpRecoveryRate => integer().named("hp_recovery_rate")();
  IntColumn get energyRecoveryRate => integer().named("energy_recovery_rate")();
  IntColumn get energyReduceRate => integer().named("energy_reduce_rate")();
  IntColumn get unionBurstLevel => integer().named("union_burst_level")();
  IntColumn get mainSkillLv1 => integer().named("main_skill_lv_1")();
  IntColumn get mainSkillLv2 => integer().named("main_skill_lv_2")();
  IntColumn get mainSkillLv3 => integer().named("main_skill_lv_3")();
  IntColumn get mainSkillLv4 => integer().named("main_skill_lv_4")();
  IntColumn get mainSkillLv5 => integer().named("main_skill_lv_5")();
  IntColumn get mainSkillLv6 => integer().named("main_skill_lv_6")();
  IntColumn get mainSkillLv7 => integer().named("main_skill_lv_7")();
  IntColumn get mainSkillLv8 => integer().named("main_skill_lv_8")();
  IntColumn get mainSkillLv9 => integer().named("main_skill_lv_9")();
  IntColumn get mainSkillLv10 => integer().named("main_skill_lv_10")();
  IntColumn get exSkillLv1 => integer().named("ex_skill_lv_1")();
  IntColumn get exSkillLv2 => integer().named("ex_skill_lv_2")();
  IntColumn get exSkillLv3 => integer().named("ex_skill_lv_3")();
  IntColumn get exSkillLv4 => integer().named("ex_skill_lv_4")();
  IntColumn get exSkillLv5 => integer().named("ex_skill_lv_5")();
  IntColumn get resistStatusId => integer().named("resist_status_id")();
  IntColumn get resistVariationId => integer().named("resist_variation_id")();
  IntColumn get accuracy => integer().named("accuracy")();
  IntColumn get breakDurability => integer().named("break_durability")();
  IntColumn get uniqueEquipmentFlag1 =>
      integer().named("unique_equipment_flag_1")();
  IntColumn get virtualHp => integer().named("virtual_hp")();
}

class TalentQuestEnemyParameter extends Table {
  @override
  String get tableName => "talent_quest_enemy_parameter";
  @override
  Set<Column> get primaryKey => {enemyId};
  IntColumn get enemyId => integer().named("enemy_id")();
  IntColumn get unitId => integer().named("unit_id")();
  TextColumn get name => text().named("name")();
  IntColumn get level => integer().named("level")();
  IntColumn get rarity => integer().named("rarity")();
  IntColumn get promotionLevel => integer().named("promotion_level")();
  IntColumn get hp => integer().named("hp")();
  IntColumn get atk => integer().named("atk")();
  IntColumn get magicStr => integer().named("magic_str")();
  RealColumn get def_ => real().named("def")();
  IntColumn get magicDef => integer().named("magic_def")();
  IntColumn get physicalCritical => integer().named("physical_critical")();
  IntColumn get magicCritical => integer().named("magic_critical")();
  IntColumn get waveHpRecovery => integer().named("wave_hp_recovery")();
  IntColumn get waveEnergyRecovery => integer().named("wave_energy_recovery")();
  IntColumn get dodge => integer().named("dodge")();
  IntColumn get physicalPenetrate => integer().named("physical_penetrate")();
  IntColumn get magicPenetrate => integer().named("magic_penetrate")();
  IntColumn get lifeSteal => integer().named("life_steal")();
  IntColumn get hpRecoveryRate => integer().named("hp_recovery_rate")();
  IntColumn get energyRecoveryRate => integer().named("energy_recovery_rate")();
  IntColumn get energyReduceRate => integer().named("energy_reduce_rate")();
  IntColumn get unionBurstLevel => integer().named("union_burst_level")();
  IntColumn get mainSkillLv1 => integer().named("main_skill_lv_1")();
  IntColumn get mainSkillLv2 => integer().named("main_skill_lv_2")();
  IntColumn get mainSkillLv3 => integer().named("main_skill_lv_3")();
  IntColumn get mainSkillLv4 => integer().named("main_skill_lv_4")();
  IntColumn get mainSkillLv5 => integer().named("main_skill_lv_5")();
  IntColumn get mainSkillLv6 => integer().named("main_skill_lv_6")();
  IntColumn get mainSkillLv7 => integer().named("main_skill_lv_7")();
  IntColumn get mainSkillLv8 => integer().named("main_skill_lv_8")();
  IntColumn get mainSkillLv9 => integer().named("main_skill_lv_9")();
  IntColumn get mainSkillLv10 => integer().named("main_skill_lv_10")();

  IntColumn get exSkillLv1 => integer().named("ex_skill_lv_1")();
  IntColumn get exSkillLv2 => integer().named("ex_skill_lv_2")();
  IntColumn get exSkillLv3 => integer().named("ex_skill_lv_3")();
  IntColumn get exSkillLv4 => integer().named("ex_skill_lv_4")();
  IntColumn get exSkillLv5 => integer().named("ex_skill_lv_5")();
  IntColumn get resistStatusId => integer().named("resist_status_id")();
  IntColumn get resistVariationId => integer().named("resist_variation_id")();
  IntColumn get accuracy => integer().named("accuracy")();
  IntColumn get breakDurability => integer().named("break_durability")();
  IntColumn get uniqueEquipmentFlag1 =>
      integer().named("unique_equipment_flag_1")();
  IntColumn get virtualHp => integer().named("virtual_hp")();
}

class EventEnemyParameter extends Table {
  @override
  String get tableName => "event_enemy_parameter";
  @override
  Set<Column> get primaryKey => {enemyId};
  IntColumn get enemyId => integer().named("enemy_id")();
  IntColumn get unitId => integer().named("unit_id")();
  IntColumn get level => integer().named("level")();
  IntColumn get rarity => integer().named("rarity")();
  IntColumn get promotionLevel => integer().named("promotion_level")();
  IntColumn get hp => integer().named("hp")();
  IntColumn get atk => integer().named("atk")();
  IntColumn get magicStr => integer().named("magic_str")();
  RealColumn get def_ => real().named("def")();
  IntColumn get magicDef => integer().named("magic_def")();
  IntColumn get physicalCritical => integer().named("physical_critical")();
  IntColumn get magicCritical => integer().named("magic_critical")();
  IntColumn get waveHpRecovery => integer().named("wave_hp_recovery")();
  IntColumn get waveEnergyRecovery => integer().named("wave_energy_recovery")();
  IntColumn get dodge => integer().named("dodge")();
  IntColumn get physicalPenetrate => integer().named("physical_penetrate")();
  IntColumn get magicPenetrate => integer().named("magic_penetrate")();
  IntColumn get lifeSteal => integer().named("life_steal")();
  IntColumn get hpRecoveryRate => integer().named("hp_recovery_rate")();
  IntColumn get energyRecoveryRate => integer().named("energy_recovery_rate")();
  IntColumn get energyReduceRate => integer().named("energy_reduce_rate")();
  IntColumn get unionBurstLevel => integer().named("union_burst_level")();
  IntColumn get mainSkillLv1 => integer().named("main_skill_lv_1")();
  IntColumn get mainSkillLv2 => integer().named("main_skill_lv_2")();
  IntColumn get mainSkillLv3 => integer().named("main_skill_lv_3")();
  IntColumn get mainSkillLv4 => integer().named("main_skill_lv_4")();
  IntColumn get mainSkillLv5 => integer().named("main_skill_lv_5")();
  IntColumn get mainSkillLv6 => integer().named("main_skill_lv_6")();
  IntColumn get mainSkillLv7 => integer().named("main_skill_lv_7")();
  IntColumn get mainSkillLv8 => integer().named("main_skill_lv_8")();
  IntColumn get mainSkillLv9 => integer().named("main_skill_lv_9")();
  IntColumn get mainSkillLv10 => integer().named("main_skill_lv_10")();
  IntColumn get exSkillLv1 => integer().named("ex_skill_lv_1")();
  IntColumn get exSkillLv2 => integer().named("ex_skill_lv_2")();
  IntColumn get exSkillLv3 => integer().named("ex_skill_lv_3")();
  IntColumn get exSkillLv4 => integer().named("ex_skill_lv_4")();
  IntColumn get exSkillLv5 => integer().named("ex_skill_lv_5")();
  IntColumn get resistStatusId => integer().named("resist_status_id")();
  IntColumn get resistVariationId => integer().named("resist_variation_id")();
  IntColumn get accuracy => integer().named("accuracy")();
}

class ShioriEnemyParameter extends Table {
  @override
  String get tableName => "shiori_enemy_parameter";
  @override
  Set<Column> get primaryKey => {enemyId};
  IntColumn get enemyId => integer().named("enemy_id")();
  IntColumn get unitId => integer().named("unit_id")();
  IntColumn get level => integer().named("level")();
  IntColumn get rarity => integer().named("rarity")();
  IntColumn get promotionLevel => integer().named("promotion_level")();
  IntColumn get hp => integer().named("hp")();
  IntColumn get atk => integer().named("atk")();
  IntColumn get magicStr => integer().named("magic_str")();
  RealColumn get def_ => real().named("def")();
  IntColumn get magicDef => integer().named("magic_def")();
  IntColumn get physicalCritical => integer().named("physical_critical")();
  IntColumn get magicCritical => integer().named("magic_critical")();
  IntColumn get waveHpRecovery => integer().named("wave_hp_recovery")();
  IntColumn get waveEnergyRecovery => integer().named("wave_energy_recovery")();
  IntColumn get dodge => integer().named("dodge")();
  IntColumn get physicalPenetrate => integer().named("physical_penetrate")();
  IntColumn get magicPenetrate => integer().named("magic_penetrate")();
  IntColumn get lifeSteal => integer().named("life_steal")();
  IntColumn get hpRecoveryRate => integer().named("hp_recovery_rate")();
  IntColumn get energyRecoveryRate => integer().named("energy_recovery_rate")();
  IntColumn get energyReduceRate => integer().named("energy_reduce_rate")();
  IntColumn get unionBurstLevel => integer().named("union_burst_level")();
  IntColumn get mainSkillLv1 => integer().named("main_skill_lv_1")();
  IntColumn get mainSkillLv2 => integer().named("main_skill_lv_2")();
  IntColumn get mainSkillLv3 => integer().named("main_skill_lv_3")();
  IntColumn get mainSkillLv4 => integer().named("main_skill_lv_4")();
  IntColumn get mainSkillLv5 => integer().named("main_skill_lv_5")();
  IntColumn get mainSkillLv6 => integer().named("main_skill_lv_6")();
  IntColumn get mainSkillLv7 => integer().named("main_skill_lv_7")();
  IntColumn get mainSkillLv8 => integer().named("main_skill_lv_8")();
  IntColumn get mainSkillLv9 => integer().named("main_skill_lv_9")();
  IntColumn get mainSkillLv10 => integer().named("main_skill_lv_10")();
  IntColumn get exSkillLv1 => integer().named("ex_skill_lv_1")();
  IntColumn get exSkillLv2 => integer().named("ex_skill_lv_2")();
  IntColumn get exSkillLv3 => integer().named("ex_skill_lv_3")();
  IntColumn get exSkillLv4 => integer().named("ex_skill_lv_4")();
  IntColumn get exSkillLv5 => integer().named("ex_skill_lv_5")();
  IntColumn get resistStatusId => integer().named("resist_status_id")();
  IntColumn get resistVariationId => integer().named("resist_variation_id")();
  IntColumn get accuracy => integer().named("accuracy")();
}

class SreEnemyParameter extends Table {
  @override
  String get tableName => "sre_enemy_parameter";
  @override
  Set<Column> get primaryKey => {enemyId};
  IntColumn get enemyId => integer().named("enemy_id")();
  IntColumn get unitId => integer().named("unit_id")();
  TextColumn get name => text().named("name")();
  IntColumn get level => integer().named("level")();
  IntColumn get rarity => integer().named("rarity")();
  IntColumn get promotionLevel => integer().named("promotion_level")();
  IntColumn get hp => integer().named("hp")();
  IntColumn get atk => integer().named("atk")();
  IntColumn get magicStr => integer().named("magic_str")();
  RealColumn get def_ => real().named("def")();
  IntColumn get magicDef => integer().named("magic_def")();
  IntColumn get physicalCritical => integer().named("physical_critical")();
  IntColumn get magicCritical => integer().named("magic_critical")();
  IntColumn get waveHpRecovery => integer().named("wave_hp_recovery")();
  IntColumn get waveEnergyRecovery => integer().named("wave_energy_recovery")();
  IntColumn get dodge => integer().named("dodge")();
  IntColumn get physicalPenetrate => integer().named("physical_penetrate")();
  IntColumn get magicPenetrate => integer().named("magic_penetrate")();
  IntColumn get lifeSteal => integer().named("life_steal")();
  IntColumn get hpRecoveryRate => integer().named("hp_recovery_rate")();
  IntColumn get energyRecoveryRate => integer().named("energy_recovery_rate")();
  IntColumn get energyReduceRate => integer().named("energy_reduce_rate")();
  IntColumn get unionBurstLevel => integer().named("union_burst_level")();
  IntColumn get mainSkillLv1 => integer().named("main_skill_lv_1")();
  IntColumn get mainSkillLv2 => integer().named("main_skill_lv_2")();
  IntColumn get mainSkillLv3 => integer().named("main_skill_lv_3")();
  IntColumn get mainSkillLv4 => integer().named("main_skill_lv_4")();
  IntColumn get mainSkillLv5 => integer().named("main_skill_lv_5")();
  IntColumn get mainSkillLv6 => integer().named("main_skill_lv_6")();
  IntColumn get mainSkillLv7 => integer().named("main_skill_lv_7")();
  IntColumn get mainSkillLv8 => integer().named("main_skill_lv_8")();
  IntColumn get mainSkillLv9 => integer().named("main_skill_lv_9")();
  IntColumn get mainSkillLv10 => integer().named("main_skill_lv_10")();
  IntColumn get exSkillLv1 => integer().named("ex_skill_lv_1")();
  IntColumn get exSkillLv2 => integer().named("ex_skill_lv_2")();
  IntColumn get exSkillLv3 => integer().named("ex_skill_lv_3")();
  IntColumn get exSkillLv4 => integer().named("ex_skill_lv_4")();
  IntColumn get exSkillLv5 => integer().named("ex_skill_lv_5")();
  IntColumn get resistStatusId => integer().named("resist_status_id")();
  IntColumn get resistVariationId => integer().named("resist_variation_id")();
  IntColumn get accuracy => integer().named("accuracy")();
  IntColumn get breakDurability => integer().named("break_durability")();
  IntColumn get uniqueEquipmentFlag1 =>
      integer().named("unique_equipment_flag_1")();
  IntColumn get virtualHp => integer().named("virtual_hp")();
}

class TowerEnemyParameter extends Table {
  @override
  String get tableName => "tower_enemy_parameter";
  @override
  Set<Column> get primaryKey => {enemyId};
  IntColumn get enemyId => integer().named("enemy_id")();
  IntColumn get unitId => integer().named("unit_id")();
  TextColumn get name => text().named("name")();
  IntColumn get level => integer().named("level")();
  IntColumn get rarity => integer().named("rarity")();
  IntColumn get promotionLevel => integer().named("promotion_level")();
  IntColumn get hp => integer().named("hp")();
  IntColumn get atk => integer().named("atk")();
  IntColumn get magicStr => integer().named("magic_str")();
  RealColumn get def_ => real().named("def")();
  IntColumn get magicDef => integer().named("magic_def")();
  IntColumn get physicalCritical => integer().named("physical_critical")();
  IntColumn get magicCritical => integer().named("magic_critical")();
  IntColumn get waveHpRecovery => integer().named("wave_hp_recovery")();
  IntColumn get waveEnergyRecovery => integer().named("wave_energy_recovery")();
  IntColumn get dodge => integer().named("dodge")();
  IntColumn get physicalPenetrate => integer().named("physical_penetrate")();
  IntColumn get magicPenetrate => integer().named("magic_penetrate")();
  IntColumn get lifeSteal => integer().named("life_steal")();
  IntColumn get hpRecoveryRate => integer().named("hp_recovery_rate")();
  IntColumn get energyRecoveryRate => integer().named("energy_recovery_rate")();
  IntColumn get energyReduceRate => integer().named("energy_reduce_rate")();
  IntColumn get unionBurstLevel => integer().named("union_burst_level")();
  IntColumn get mainSkillLv1 => integer().named("main_skill_lv_1")();
  IntColumn get mainSkillLv2 => integer().named("main_skill_lv_2")();
  IntColumn get mainSkillLv3 => integer().named("main_skill_lv_3")();
  IntColumn get mainSkillLv4 => integer().named("main_skill_lv_4")();
  IntColumn get mainSkillLv5 => integer().named("main_skill_lv_5")();
  IntColumn get mainSkillLv6 => integer().named("main_skill_lv_6")();
  IntColumn get mainSkillLv7 => integer().named("main_skill_lv_7")();
  IntColumn get mainSkillLv8 => integer().named("main_skill_lv_8")();
  IntColumn get mainSkillLv9 => integer().named("main_skill_lv_9")();
  IntColumn get mainSkillLv10 => integer().named("main_skill_lv_10")();
  IntColumn get exSkillLv1 => integer().named("ex_skill_lv_1")();
  IntColumn get exSkillLv2 => integer().named("ex_skill_lv_2")();
  IntColumn get exSkillLv3 => integer().named("ex_skill_lv_3")();
  IntColumn get exSkillLv4 => integer().named("ex_skill_lv_4")();
  IntColumn get exSkillLv5 => integer().named("ex_skill_lv_5")();
  IntColumn get resistStatusId => integer().named("resist_status_id")();
  IntColumn get resistVariationId => integer().named("resist_variation_id")();
  IntColumn get accuracy => integer().named("accuracy")();
  IntColumn get enemyColor => integer().named("enemy_color")();
}

class SevenEnemyParameter extends Table {
  @override
  String get tableName => "seven_enemy_parameter";
  @override
  Set<Column> get primaryKey => {enemyId};
  IntColumn get enemyId => integer().named("enemy_id")();
  IntColumn get unitId => integer().named("unit_id")();
  TextColumn get name => text().named("name")();
  IntColumn get level => integer().named("level")();
  IntColumn get rarity => integer().named("rarity")();
  IntColumn get promotionLevel => integer().named("promotion_level")();
  IntColumn get hp => integer().named("hp")();
  IntColumn get atk => integer().named("atk")();
  IntColumn get magicStr => integer().named("magic_str")();
  RealColumn get def_ => real().named("def")();
  IntColumn get magicDef => integer().named("magic_def")();
  IntColumn get physicalCritical => integer().named("physical_critical")();
  IntColumn get magicCritical => integer().named("magic_critical")();
  IntColumn get waveHpRecovery => integer().named("wave_hp_recovery")();
  IntColumn get waveEnergyRecovery => integer().named("wave_energy_recovery")();
  IntColumn get dodge => integer().named("dodge")();
  IntColumn get physicalPenetrate => integer().named("physical_penetrate")();
  IntColumn get magicPenetrate => integer().named("magic_penetrate")();
  IntColumn get lifeSteal => integer().named("life_steal")();
  IntColumn get hpRecoveryRate => integer().named("hp_recovery_rate")();
  IntColumn get energyRecoveryRate => integer().named("energy_recovery_rate")();
  IntColumn get energyReduceRate => integer().named("energy_reduce_rate")();
  IntColumn get unionBurstLevel => integer().named("union_burst_level")();
  IntColumn get mainSkillLv1 => integer().named("main_skill_lv_1")();
  IntColumn get mainSkillLv2 => integer().named("main_skill_lv_2")();
  IntColumn get mainSkillLv3 => integer().named("main_skill_lv_3")();
  IntColumn get mainSkillLv4 => integer().named("main_skill_lv_4")();
  IntColumn get mainSkillLv5 => integer().named("main_skill_lv_5")();
  IntColumn get mainSkillLv6 => integer().named("main_skill_lv_6")();
  IntColumn get mainSkillLv7 => integer().named("main_skill_lv_7")();
  IntColumn get mainSkillLv8 => integer().named("main_skill_lv_8")();
  IntColumn get mainSkillLv9 => integer().named("main_skill_lv_9")();
  IntColumn get mainSkillLv10 => integer().named("main_skill_lv_10")();
  IntColumn get exSkillLv1 => integer().named("ex_skill_lv_1")();
  IntColumn get exSkillLv2 => integer().named("ex_skill_lv_2")();
  IntColumn get exSkillLv3 => integer().named("ex_skill_lv_3")();
  IntColumn get exSkillLv4 => integer().named("ex_skill_lv_4")();
  IntColumn get exSkillLv5 => integer().named("ex_skill_lv_5")();
  IntColumn get resistStatusId => integer().named("resist_status_id")();
  IntColumn get resistVariationId => integer().named("resist_variation_id")();
  IntColumn get accuracy => integer().named("accuracy")();
  IntColumn get breakDurability => integer().named("break_durability")();
  IntColumn get uniqueEquipmentFlag1 =>
      integer().named("unique_equipment_flag_1")();
  IntColumn get virtualHp => integer().named("virtual_hp")();
}

/// Enemy parameters used by the dimensional-fault (sekai) game mode.
///
/// Unlike the other enemy parameter tables, the primary key in the source
/// database is named `sekai_enemy_id` and there is no `resist_variation_id`.
class SekaiEnemyParameter extends Table {
  @override
  String get tableName => "sekai_enemy_parameter";
  @override
  Set<Column> get primaryKey => {sekaiEnemyId};
  IntColumn get sekaiEnemyId => integer().named("sekai_enemy_id")();
  IntColumn get unitId => integer().named("unit_id")();
  TextColumn get name => text().named("name")();
  IntColumn get level => integer().named("level")();
  IntColumn get rarity => integer().named("rarity")();
  IntColumn get promotionLevel => integer().named("promotion_level")();
  IntColumn get hp => integer().named("hp")();
  IntColumn get atk => integer().named("atk")();
  IntColumn get magicStr => integer().named("magic_str")();
  RealColumn get def_ => real().named("def")();
  IntColumn get magicDef => integer().named("magic_def")();
  IntColumn get physicalCritical => integer().named("physical_critical")();
  IntColumn get magicCritical => integer().named("magic_critical")();
  IntColumn get waveHpRecovery => integer().named("wave_hp_recovery")();
  IntColumn get waveEnergyRecovery => integer().named("wave_energy_recovery")();
  IntColumn get dodge => integer().named("dodge")();
  IntColumn get physicalPenetrate => integer().named("physical_penetrate")();
  IntColumn get magicPenetrate => integer().named("magic_penetrate")();
  IntColumn get lifeSteal => integer().named("life_steal")();
  IntColumn get hpRecoveryRate => integer().named("hp_recovery_rate")();
  IntColumn get energyRecoveryRate => integer().named("energy_recovery_rate")();
  IntColumn get energyReduceRate => integer().named("energy_reduce_rate")();
  IntColumn get unionBurstLevel => integer().named("union_burst_level")();
  IntColumn get mainSkillLv1 => integer().named("main_skill_lv_1")();
  IntColumn get mainSkillLv2 => integer().named("main_skill_lv_2")();
  IntColumn get mainSkillLv3 => integer().named("main_skill_lv_3")();
  IntColumn get mainSkillLv4 => integer().named("main_skill_lv_4")();
  IntColumn get mainSkillLv5 => integer().named("main_skill_lv_5")();
  IntColumn get mainSkillLv6 => integer().named("main_skill_lv_6")();
  IntColumn get mainSkillLv7 => integer().named("main_skill_lv_7")();
  IntColumn get mainSkillLv8 => integer().named("main_skill_lv_8")();
  IntColumn get mainSkillLv9 => integer().named("main_skill_lv_9")();
  IntColumn get mainSkillLv10 => integer().named("main_skill_lv_10")();
  IntColumn get exSkillLv1 => integer().named("ex_skill_lv_1")();
  IntColumn get exSkillLv2 => integer().named("ex_skill_lv_2")();
  IntColumn get exSkillLv3 => integer().named("ex_skill_lv_3")();
  IntColumn get exSkillLv4 => integer().named("ex_skill_lv_4")();
  IntColumn get exSkillLv5 => integer().named("ex_skill_lv_5")();
  IntColumn get resistStatusId => integer().named("resist_status_id")();
  IntColumn get accuracy => integer().named("accuracy")();
}

class EnemyTalentWeakness extends Table {
  @override
  String get tableName => "enemy_talent_weakness";
  @override
  Set<Column> get primaryKey => {enemyId};

  IntColumn get enemyId => integer().named("enemy_id")();
  IntColumn get resistId => integer().named("resist_id")();
}

class TalentWeakness extends Table {
  @override
  String get tableName => "talent_weakness";
  @override
  Set<Column> get primaryKey => {resistId};

  IntColumn get resistId => integer().named("resist_id")();
  IntColumn get talent1 => integer().named("talent_1")();
  IntColumn get talent2 => integer().named("talent_2")();
  IntColumn get talent3 => integer().named("talent_3")();
  IntColumn get talent4 => integer().named("talent_4")();
  IntColumn get talent5 => integer().named("talent_5")();
}

class EnemyMParts extends Table {
  @override
  String get tableName => "enemy_m_parts";
  @override
  Set<Column> get primaryKey => {enemyId};

  IntColumn get enemyId => integer().named("enemy_id")();
  TextColumn get name => text().named("name")();
  IntColumn get childEnemyParameter1 =>
      integer().named("child_enemy_parameter_1")();
  IntColumn get childEnemyParameter2 =>
      integer().named("child_enemy_parameter_2")();
  IntColumn get childEnemyParameter3 =>
      integer().named("child_enemy_parameter_3")();
  IntColumn get childEnemyParameter4 =>
      integer().named("child_enemy_parameter_4")();
  IntColumn get childEnemyParameter5 =>
      integer().named("child_enemy_parameter_5")();
}

class ClanBattle2MapData extends Table {
  @override
  String get tableName => "clan_battle_2_map_data";
  @override
  Set<Column> get primaryKey => {id};

  IntColumn get id => integer().named("id")();
  IntColumn get clanBattleId => integer().named("clan_battle_id")();
  IntColumn get mapBg => integer().named("map_bg")();
  IntColumn get difficulty => integer().named("difficulty")();
  IntColumn get lapNumFrom => integer().named("lap_num_from")();
  IntColumn get lapNumTo => integer().named("lap_num_to")();
  IntColumn get bossId1 => integer().named("boss_id_1")();
  IntColumn get bossId2 => integer().named("boss_id_2")();
  IntColumn get bossId3 => integer().named("boss_id_3")();
  IntColumn get bossId4 => integer().named("boss_id_4")();
  IntColumn get bossId5 => integer().named("boss_id_5")();
  IntColumn get auraEffect => integer().named("aura_effect")();
  IntColumn get rslUnlockLap => integer().named("rsl_unlock_lap")();
  IntColumn get phase => integer().named("phase")();
  IntColumn get waveGroupId1 => integer().named("wave_group_id_1")();
  IntColumn get waveGroupId2 => integer().named("wave_group_id_2")();
  IntColumn get waveGroupId3 => integer().named("wave_group_id_3")();
  IntColumn get waveGroupId4 => integer().named("wave_group_id_4")();
  IntColumn get waveGroupId5 => integer().named("wave_group_id_5")();
  IntColumn get fixRewardId1 => integer().named("fix_reward_id_1")();
  IntColumn get fixRewardId2 => integer().named("fix_reward_id_2")();
  IntColumn get fixRewardId3 => integer().named("fix_reward_id_3")();
  IntColumn get fixRewardId4 => integer().named("fix_reward_id_4")();
  IntColumn get fixRewardId5 => integer().named("fix_reward_id_5")();
  IntColumn get damageRankId1 => integer().named("damage_rank_id_1")();
  IntColumn get damageRankId2 => integer().named("damage_rank_id_2")();
  IntColumn get damageRankId3 => integer().named("damage_rank_id_3")();
  IntColumn get damageRankId4 => integer().named("damage_rank_id_4")();
  IntColumn get damageRankId5 => integer().named("damage_rank_id_5")();
  RealColumn get rewardGoldCoefficient =>
      real().named("reward_gold_coefficient")();
  IntColumn get limitedMana => integer().named("limited_mana").nullable()();
  IntColumn get lastAttackRewardId =>
      integer().named("last_attack_reward_id")();
  RealColumn get scoreCoefficient1 => real().named("score_coefficient_1")();
  RealColumn get scoreCoefficient2 => real().named("score_coefficient_2")();
  RealColumn get scoreCoefficient3 => real().named("score_coefficient_3")();
  RealColumn get scoreCoefficient4 => real().named("score_coefficient_4")();
  RealColumn get scoreCoefficient5 => real().named("score_coefficient_5")();
  IntColumn get paramAdjustId => integer().named("param_adjust_id")();
  IntColumn get paramAdjustInterval =>
      integer().named("param_adjust_interval")();
}

class ClanBattleSchedule extends Table {
  @override
  String get tableName => "clan_battle_schedule";
  @override
  Set<Column> get primaryKey => {clanBattleId};

  IntColumn get clanBattleId => integer().named("clan_battle_id")();
  IntColumn get releaseMonth => integer().named("release_month")();
  IntColumn get lastClanBattleId => integer().named("last_clan_battle_id")();
  IntColumn get pointPerStamina => integer().named("point_per_stamina")();
  IntColumn get costGroupId => integer().named("cost_group_id")();
  IntColumn get costGroupIdS => integer().named("cost_group_id_s")();
  TextColumn get mapBgm => text().named("map_bgm")();
  IntColumn get resourceId => integer().named("resource_id")();
  TextColumn get startTime => text().named("start_time")();
  TextColumn get endTime => text().named("end_time")();
  TextColumn get modeChangeStartTime =>
      text().named("mode_change_start_time")();
  TextColumn get modeChangeEndTime => text().named("mode_change_end_time")();
  TextColumn get modeChangeRemindTime =>
      text().named("mode_change_remind_time")();
}

class WaveGroupData extends Table {
  @override
  String get tableName => "wave_group_data";
  @override
  Set<Column> get primaryKey => {id};

  IntColumn get id => integer().named("id")();
  IntColumn get waveGroupId => integer().named("wave_group_id")();
  IntColumn get odds => integer().named("odds")();

  IntColumn get enemyId1 => integer().named("enemy_id_1")();
  IntColumn get dropGold1 => integer().named("drop_gold_1")();
  IntColumn get dropRewardId1 => integer().named("drop_reward_id_1")();

  IntColumn get enemyId2 => integer().named("enemy_id_2")();
  IntColumn get dropGold2 => integer().named("drop_gold_2")();
  IntColumn get dropRewardId2 => integer().named("drop_reward_id_2")();

  IntColumn get enemyId3 => integer().named("enemy_id_3")();
  IntColumn get dropGold3 => integer().named("drop_gold_3")();
  IntColumn get dropRewardId3 => integer().named("drop_reward_id_3")();

  IntColumn get enemyId4 => integer().named("enemy_id_4")();
  IntColumn get dropGold4 => integer().named("drop_gold_4")();
  IntColumn get dropRewardId4 => integer().named("drop_reward_id_4")();

  IntColumn get enemyId5 => integer().named("enemy_id_5")();
  IntColumn get dropGold5 => integer().named("drop_gold_5")();
  IntColumn get dropRewardId5 => integer().named("drop_reward_id_5")();

  IntColumn get guestEnemyId => integer().named("guest_enemy_id")();
  IntColumn get guestLane => integer().named("guest_lane")();
}

class DungeonArea extends Table {
  @override
  String get tableName => 'dungeon_area';
  @override
  Set<Column> get primaryKey => {dungeonAreaId};

  IntColumn get dungeonAreaId => integer().named('dungeon_area_id')();
  TextColumn get dungeonName => text().named('dungeon_name')();
}

class DungeonQuestData extends Table {
  @override
  String get tableName => 'dungeon_quest_data';
  @override
  Set<Column> get primaryKey => {questId};

  IntColumn get questId => integer().named('quest_id')();
  IntColumn get dungeonAreaId => integer().named('dungeon_area_id')();
  IntColumn get floorNum => integer().named('floor_num')();
  IntColumn get waveGroupId => integer().named('wave_group_id')();
}

class DungeonSpecialBattle extends Table {
  @override
  String get tableName => 'dungeon_special_battle';
  @override
  Set<Column> get primaryKey => {specialBattleId};

  IntColumn get specialBattleId => integer().named('special_battle_id')();
  IntColumn get questId => integer().named('quest_id')();
  IntColumn get waveGroupId => integer().named('wave_group_id')();
}

class DungeonPatternBattle extends Table {
  @override
  String get tableName => 'dungeon_pattern_battle';
  @override
  Set<Column> get primaryKey => {id};

  IntColumn get id => integer().named('id')();
  IntColumn get questId => integer().named('quest_id')();
  IntColumn get waveGroupId => integer().named('wave_group_id')();
}

class SreBossData extends Table {
  @override
  String get tableName => 'sre_boss_data';
  @override
  Set<Column> get primaryKey => {sreBossId};

  IntColumn get sreBossId => integer().named('sre_boss_id')();
  IntColumn get sreId => integer().named('sre_id')();
  TextColumn get name => text().named('name')();
  IntColumn get phase => integer().named('phase')();
}

class SreQuestDifficultyData extends Table {
  @override
  String get tableName => 'sre_quest_difficulty_data';

  IntColumn get sreId => integer().named('sre_id')();
  IntColumn get sreBossId => integer().named('sre_boss_id')();
  IntColumn get difficulty => integer().named('difficulty')();
  IntColumn get waveGroupId => integer().named('wave_group_id')();
  IntColumn get iconId => integer().named('icon_id')();
}

class SreWaveGroupData extends Table {
  @override
  String get tableName => 'sre_wave_group_data';
  @override
  Set<Column> get primaryKey => {id};

  IntColumn get id => integer().named('id')();
  IntColumn get waveGroupId => integer().named('wave_group_id')();
  IntColumn get enemyId1 => integer().named('enemy_id_1')();
  IntColumn get enemyId2 => integer().named('enemy_id_2')();
  IntColumn get enemyId3 => integer().named('enemy_id_3')();
  IntColumn get enemyId4 => integer().named('enemy_id_4')();
  IntColumn get enemyId5 => integer().named('enemy_id_5')();
}

class AbyssSchedule extends Table {
  @override
  String get tableName => 'abyss_schedule';
  @override
  Set<Column> get primaryKey => {abyssId};

  IntColumn get abyssId => integer().named('abyss_id')();
  TextColumn get title => text().named('title')();
  IntColumn get talentId => integer().named('talent_id')();
  TextColumn get startTime => text().named('start_time')();
  TextColumn get endTime => text().named('end_time')();
  IntColumn get bossTicketId => integer().named('boss_ticket_id')();
}

class AbyssBossData extends Table {
  @override
  String get tableName => 'abyss_boss_data';
  @override
  Set<Column> get primaryKey => {bossId};

  IntColumn get abyssId => integer().named('abyss_id')();
  IntColumn get bossId => integer().named('boss_id')();
  IntColumn get difficulty => integer().named('difficulty')();
  IntColumn get waveGroupId => integer().named('wave_group_id')();
}

class AbyssWaveGroupData extends Table {
  @override
  String get tableName => 'abyss_wave_group_data';
  @override
  Set<Column> get primaryKey => {id};

  IntColumn get id => integer().named('id')();
  IntColumn get waveGroupId => integer().named('wave_group_id')();
  IntColumn get enemyId1 => integer().named('enemy_id_1')();
  IntColumn get enemyId2 => integer().named('enemy_id_2')();
  IntColumn get enemyId3 => integer().named('enemy_id_3')();
  IntColumn get enemyId4 => integer().named('enemy_id_4')();
  IntColumn get enemyId5 => integer().named('enemy_id_5')();
}

class TalentQuestBattleEffect extends Table {
  @override
  String get tableName => 'talent_quest_battle_effect';
  @override
  Set<Column> get primaryKey => {id};

  IntColumn get id => integer().named('id')();
  IntColumn get questId => integer().named('quest_id')();
  TextColumn get effectName => text().named('effect_name')();
  TextColumn get description => text().named('description')();
  TextColumn get iconName => text().named('icon_name')();
}

class AbyssBattleEffect extends Table {
  @override
  String get tableName => 'abyss_battle_effect';
  @override
  Set<Column> get primaryKey => {id};

  IntColumn get id => integer().named('id')();
  IntColumn get questId => integer().named('quest_id')();
  TextColumn get effectName => text().named('effect_name')();
  TextColumn get description => text().named('description')();
  TextColumn get iconName => text().named('icon_name')();
}

class AbyssEnemyParameter extends Table {
  @override
  String get tableName => 'abyss_enemy_parameter';
  @override
  Set<Column> get primaryKey => {enemyId};

  IntColumn get enemyId => integer().named('enemy_id')();
  IntColumn get unitId => integer().named('unit_id')();
  TextColumn get name => text().named('name')();
  IntColumn get level => integer().named('level')();
  IntColumn get rarity => integer().named('rarity')();
  IntColumn get promotionLevel => integer().named('promotion_level')();
  IntColumn get hp => integer().named('hp')();
  IntColumn get atk => integer().named('atk')();
  IntColumn get magicStr => integer().named('magic_str')();
  RealColumn get def_ => real().named('def')();
  IntColumn get magicDef => integer().named('magic_def')();
  IntColumn get physicalCritical => integer().named('physical_critical')();
  IntColumn get magicCritical => integer().named('magic_critical')();
  IntColumn get waveHpRecovery => integer().named('wave_hp_recovery')();
  IntColumn get waveEnergyRecovery => integer().named('wave_energy_recovery')();
  IntColumn get dodge => integer().named('dodge')();
  IntColumn get physicalPenetrate => integer().named('physical_penetrate')();
  IntColumn get magicPenetrate => integer().named('magic_penetrate')();
  IntColumn get lifeSteal => integer().named('life_steal')();
  IntColumn get hpRecoveryRate => integer().named('hp_recovery_rate')();
  IntColumn get energyRecoveryRate => integer().named('energy_recovery_rate')();
  IntColumn get energyReduceRate => integer().named('energy_reduce_rate')();
  IntColumn get unionBurstLevel => integer().named('union_burst_level')();
  IntColumn get mainSkillLv1 => integer().named('main_skill_lv_1')();
  IntColumn get mainSkillLv2 => integer().named('main_skill_lv_2')();
  IntColumn get mainSkillLv3 => integer().named('main_skill_lv_3')();
  IntColumn get mainSkillLv4 => integer().named('main_skill_lv_4')();
  IntColumn get mainSkillLv5 => integer().named('main_skill_lv_5')();
  IntColumn get mainSkillLv6 => integer().named('main_skill_lv_6')();
  IntColumn get mainSkillLv7 => integer().named('main_skill_lv_7')();
  IntColumn get mainSkillLv8 => integer().named('main_skill_lv_8')();
  IntColumn get mainSkillLv9 => integer().named('main_skill_lv_9')();
  IntColumn get mainSkillLv10 => integer().named('main_skill_lv_10')();
  IntColumn get exSkillLv1 => integer().named('ex_skill_lv_1')();
  IntColumn get exSkillLv2 => integer().named('ex_skill_lv_2')();
  IntColumn get exSkillLv3 => integer().named('ex_skill_lv_3')();
  IntColumn get exSkillLv4 => integer().named('ex_skill_lv_4')();
  IntColumn get exSkillLv5 => integer().named('ex_skill_lv_5')();
  IntColumn get resistStatusId => integer().named('resist_status_id')();
  IntColumn get resistVariationId => integer().named('resist_variation_id')();
  IntColumn get accuracy => integer().named('accuracy')();
  IntColumn get breakDurability => integer().named('break_durability')();
  IntColumn get uniqueEquipmentFlag1 =>
      integer().named('unique_equipment_flag_1')();
  IntColumn get virtualHp => integer().named('virtual_hp')();
}
