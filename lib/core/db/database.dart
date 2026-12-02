import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:misora_note/features/component/base.dart';
import 'dart:io';
import 'model.dart';
import 'table.dart';

part 'database.g.dart';

int toIntOrNull(String? s) => s == null ? -1 : int.tryParse(s.trim()) ?? -1;
const maxUnitId = 200000;
final kannaIds = [170101, 170201];

const enemyParameterTables = <EnemyType, ({String tableName, String idColumn})>{
  EnemyType.normal: (tableName: 'enemy_parameter', idColumn: 'enemy_id'),
  EnemyType.event: (tableName: 'event_enemy_parameter', idColumn: 'enemy_id'),
  EnemyType.abyss: (tableName: 'abyss_enemy_parameter', idColumn: 'enemy_id'),
  EnemyType.mirage: (
    tableName: 'mirage_enemy_parameter',
    idColumn: 'enemy_id',
  ),
  EnemyType.talentQuest: (
    tableName: 'talent_quest_enemy_parameter',
    idColumn: 'enemy_id',
  ),
  EnemyType.shiori: (tableName: 'shiori_enemy_parameter', idColumn: 'enemy_id'),
  EnemyType.sre: (tableName: 'sre_enemy_parameter', idColumn: 'enemy_id'),
  EnemyType.tower: (tableName: 'tower_enemy_parameter', idColumn: 'enemy_id'),
  EnemyType.seven: (tableName: 'seven_enemy_parameter', idColumn: 'enemy_id'),
  EnemyType.sekai: (
    tableName: 'sekai_enemy_parameter',
    idColumn: 'sekai_enemy_id',
  ),
};

@DriftDatabase(
  tables: [
    UnitProfile,
    RedeemUnit,
    UnitData,
    UniqueEquipmentEnhanceData,
    ActualUnitBackground,
    Rarity6QuestData,
    SkillData,
    UnitSkillData,
    SkillAction,
    AilmentData,
    UnitAttackPattern,
    SpSkillLabelData,
    UnitSkillDataRF,
    UnitUniqueEquip,
    UnitUniqueEquipment,
    UniqueEquipEnhanceRate,
    UniqueEquipmentData,
    UniqueEquipmentEnhanceData,
    UnlockUnitCondition,
    UnitTalent,
    UnitRoleData,
    UnitEnemyData,
    EventEnemyParameter,
    TalentQuestEnemyParameter,
    ShioriEnemyParameter,
    SreEnemyParameter,
    TowerEnemyParameter,
    SevenEnemyParameter,
    EnemyParameter,
    EnemyTalentWeakness,
    TalentWeakness,
    EnemyMParts,
    ClanBattle2MapData,
    ClanBattleSchedule,
    WaveGroupData,
    CharaIdentity,
    CharaStoryStatus,
    StoryDetail,
    TalentQuestData,
    TalentQuestClearReward01,
    TalentQuestClearReward02,
    TalentQuestClearReward03,
    TalentQuestClearReward04,
    TalentQuestClearReward05,
    TalentQuestWaveGroupData,
    TalentQuestBattleEffect,
    DungeonArea,
    DungeonQuestData,
    DungeonSpecialBattle,
    DungeonPatternBattle,
    SreBossData,
    SreQuestDifficultyData,
    SreWaveGroupData,
    AbyssSchedule,
    AbyssBossData,
    AbyssWaveGroupData,
    AbyssEnemyParameter,
    AbyssBattleEffect,
    GachaData,
    GachaExchangeLineup,
  ],
)
class AppDb extends _$AppDb {
  late List<int> exCharacter; // 可兑换角色列表
  late List<int> r6Units; // 所有 6 星角色列表
  late List<int> unique1Units; // 所有专一1角色列表
  late List<int> unique2Units; // 所有专一2角色列表
  Map<int, Set<int>> _unitsByRole = {};
  Set<int> _unique1SpUnits = {};
  late (int, int) maxUniqueEquipLv; // 最大的专一，二等级
  late File dbFile;
  int unitNum = 0;
  Set<String>? _knownTables;

  AppDb(String sqliteFile)
    : dbFile = File(sqliteFile),
      super(NativeDatabase(File(sqliteFile)));

  bool get hasUnitRoles => _unitsByRole.isNotEmpty;

  bool get hasUnique1SpUnits => _unique1SpUnits.isNotEmpty;

  Future<void> init() async {
    unitNum = (await getUnitsData()).length;
    exCharacter = await getExUnitsList();
    maxUniqueEquipLv = (
      await getMaxUniqueEquipLv(1),
      await getMaxUniqueEquipLv(2),
    );
    r6Units = await getR6Units();
    unique1Units = (await getallUniqueEquip(
      slot: 1,
    )).map((e) => e.unitId).toSet().toList();
    unique2Units = (await getallUniqueEquip(
      slot: 2,
    )).map((e) => e.unitId).toSet().toList();
    final tables = await _databaseTables();
    _unitsByRole = await _getUnitsByRole(tables);
    _unique1SpUnits = await _getUnique1SpUnits(tables);
  }

  Future<Map<int, Set<int>>> _getUnitsByRole(Set<String> tables) async {
    final table = unitRoleData;
    final tableName = table.tableName;
    if (!tables.contains(tableName) ||
        !(await _tableColumns(
          tableName,
        )).containsAll({table.unitId.name, table.unitRoleId.name})) {
      return {};
    }
    final query = selectOnly(table)
      ..addColumns([table.unitId, table.unitRoleId]);
    final roles = <int, Set<int>>{};
    for (final row in await query.get()) {
      final roleId = row.read(table.unitRoleId);
      final unitId = row.read(table.unitId);
      if (roleId != null &&
          unitId != null &&
          UnitRoleType.fromValue(roleId) != null) {
        (roles[roleId] ??= {}).add(unitId);
      }
    }
    return roles;
  }

  Future<Set<int>> _getUnique1SpUnits(Set<String> tables) async {
    for (final table in ['ex_unique_equipment_1', 'ex_unique_equipment1']) {
      if (!tables.contains(table) ||
          !(await _tableColumns(table)).contains('equipment_id')) {
        continue;
      }
      final rows = await customSelect('''
        SELECT DISTINCT equip.unit_id
        FROM unit_unique_equipment AS equip
        JOIN $table AS special ON special.equipment_id = equip.equip_id
        WHERE equip.equip_slot = 1
      ''').get();
      final units = rows.map((row) => row.read<int>('unit_id')).toSet();
      if (units.isNotEmpty) return units;
    }
    return {};
  }

  Future<Set<String>> _tableColumns(String tableName) async {
    final rows = await customSelect('PRAGMA table_info($tableName)').get();
    return rows.map((row) => row.data['name']).whereType<String>().toSet();
  }

  Future<Set<String>> _databaseTables() async {
    final cached = _knownTables;
    if (cached != null) return cached;
    final rows = await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table'",
    ).get();
    return _knownTables = rows.map((row) => row.read<String>('name')).toSet();
  }

  DateTime? _parseScheduleTime(String value, int utcOffsetHours) {
    final match = RegExp(
      r'^(\d{4})[/-](\d{1,2})[/-](\d{1,2})(?:\s+(\d{1,2}):(\d{1,2})(?::(\d{1,2}))?)?$',
    ).firstMatch(value.trim().replaceAll(RegExp(r'\s+'), ' '));
    if (match == null) return null;

    final serverTime = DateTime.utc(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
      int.parse(match.group(4) ?? '0'),
      int.parse(match.group(5) ?? '0'),
      int.parse(match.group(6) ?? '0'),
    );
    return serverTime.subtract(Duration(hours: utcOffsetHours));
  }

  Future<void> _appendScheduleRows(
    List<GameScheduleEvent> target, {
    required String sql,
    required ScheduleEventType type,
    required int utcOffsetHours,
  }) async {
    try {
      final rows = await customSelect(sql).get();
      for (final row in rows) {
        final startTime = _parseScheduleTime(
          row.read<String>('start_time'),
          utcOffsetHours,
        );
        var endTime = _parseScheduleTime(
          row.read<String>('end_time'),
          utcOffsetHours,
        );
        if (startTime == null || endTime == null) continue;
        if (type == ScheduleEventType.clanBattle) {
          endTime = startTime.add(
            const Duration(days: 5, hours: -5, seconds: -1),
          );
        }

        String cleanText(String value) => value
            .replaceAll(r'\n', ' ')
            .replaceAll('\n', ' ')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();

        target.add(
          GameScheduleEvent(
            id: row.read<String>('event_key'),
            title: cleanText(row.read<String>('title')),
            subtitle: cleanText(row.read<String>('subtitle')),
            type: type,
            startTime: startTime,
            endTime: endTime,
            visualId: switch (row.data['visual_id']) {
              final num value => value.toInt(),
              final String value => int.tryParse(value),
              _ => null,
            },
            unitIds: (row.data['unit_ids']?.toString() ?? '')
                .split(',')
                .map((value) => int.tryParse(value.trim()))
                .whereType<int>()
                .toList(growable: false),
            details: (row.data['details']?.toString() ?? '')
                .split(RegExp(r'\\n|\n'))
                .map(cleanText)
                .where((value) => value.isNotEmpty)
                .toList(growable: false),
            badgeLabel: row.data['badge_label']?.toString() ?? '',
          ),
        );
      }
    } catch (_) {
      // Regional and older databases do not always contain the same schedule
      // schema. A missing source should not hide events from other sources.
    }
  }

  Future<List<GameScheduleEvent>> getScheduleEvents({
    required int utcOffsetHours,
  }) async {
    final tables = await _databaseTables();
    final events = <GameScheduleEvent>[];

    if (tables.containsAll({'hatsune_schedule', 'event_story_data'})) {
      await _appendScheduleRows(
        events,
        type: ScheduleEventType.story,
        utcOffsetHours: utcOffsetHours,
        sql: '''
          SELECT
            CAST(h.event_id AS TEXT) AS event_key,
            COALESCE(NULLIF(story.title, ''), '剧情活动') AS title,
            '' AS subtitle,
            h.event_id AS visual_id,
            CAST(h.banner_unit_id AS TEXT) AS unit_ids,
            h.start_time,
            h.end_time
          FROM hatsune_schedule AS h
          LEFT JOIN event_story_data AS story
            ON story.story_group_id =
              ((CASE WHEN h.original_event_id = 0
                THEN h.event_id ELSE h.original_event_id END) % 10000 + 5000)
          ORDER BY h.event_id DESC
          LIMIT 20
        ''',
      );
    }

    if (tables.containsAll({'seven_schedule', 'seven_event_setting'})) {
      await _appendScheduleRows(
        events,
        type: ScheduleEventType.story,
        utcOffsetHours: utcOffsetHours,
        sql: '''
          SELECT
            CAST(s.event_id AS TEXT) AS event_key,
            COALESCE(NULLIF(setting.title, ''), '剧情活动') AS title,
            '' AS subtitle,
            s.event_id AS visual_id,
            CAST(setting.banner_unit_id AS TEXT) AS unit_ids,
            s.start_time,
            s.end_time
          FROM seven_schedule AS s
          LEFT JOIN seven_event_setting AS setting
            ON setting.event_id = s.event_id
          ORDER BY s.event_id DESC
          LIMIT 20
        ''',
      );
    }

    if (tables.contains('gacha_data')) {
      final gachaUnitIds = tables.contains('gacha_exchange_lineup')
          ? '''
            (SELECT GROUP_CONCAT(lineup.unit_id)
             FROM gacha_exchange_lineup AS lineup
             WHERE lineup.exchange_id = g.exchange_id
               AND (lineup.pickup_gacha_id = 0
                 OR lineup.pickup_gacha_id = g.gacha_id)) AS unit_ids,
          '''
          : "'' AS unit_ids,";
      final isLimitedGacha =
          tables.containsAll({'gacha_exchange_lineup', 'unit_data'})
          ? '''
            EXISTS (
              SELECT 1
              FROM gacha_exchange_lineup AS lineup
              LEFT JOIN unit_data AS unit ON unit.unit_id = lineup.unit_id
              WHERE lineup.exchange_id = g.exchange_id
                AND (
                  COALESCE(unit.is_limited, 0) = 1
                  OR lineup.unit_id IN (170101, 170201)
                )
            )
          '''
          : "(g.gacha_name LIKE '%限定%' OR g.description LIKE '%限定%')";
      final gachaBadgeLabel =
          '''
            CASE
              WHEN g.gacha_name IN (
                'ピックアップガチャ', '精選轉蛋', '限定精選轉蛋',
                '精选扭蛋', 'PICK UP扭蛋'
              )
              THEN CASE WHEN $isLimitedGacha THEN '限定' ELSE '常驻' END
              WHEN g.gacha_name IN (
                'プライズガチャ', '獎勵轉蛋', '附奖扭蛋'
              )
              THEN CASE
                WHEN $isLimitedGacha THEN '复刻限定'
                ELSE '复刻常驻'
              END
              WHEN g.gacha_name IN (
                'プリンセスフェス', '公主祭典', '公主庆典'
              )
              THEN '公主庆典'
              WHEN g.gacha_name LIKE '%Anniversary%'
                OR g.gacha_name LIKE '%周年%'
              THEN '周年'
              WHEN g.gacha_name LIKE '%選べるプライズ%'
                OR g.gacha_name LIKE '%选择%'
                OR g.gacha_name LIKE '%自选%'
                OR g.gacha_name LIKE '%自選%'
              THEN CASE
                WHEN g.gacha_name LIKE '%自选精选%' THEN '自选'
                ELSE '复刻自选'
              END
              WHEN $isLimitedGacha THEN '限定'
              ELSE '常驻'
            END AS badge_label,
          ''';
      await _appendScheduleRows(
        events,
        type: ScheduleEventType.gacha,
        utcOffsetHours: utcOffsetHours,
        sql:
            '''
          SELECT
            CAST(g.gacha_id AS TEXT) AS event_key,
            COALESCE(NULLIF(g.gacha_name, ''), '扭蛋') AS title,
            COALESCE(g.description, '') AS subtitle,
            $gachaUnitIds
            $gachaBadgeLabel
            g.start_time,
            g.end_time
          FROM gacha_data AS g
          WHERE CAST(g.gacha_id AS TEXT) NOT LIKE '1%'
            AND CAST(g.gacha_id AS TEXT) NOT LIKE '2%'
            AND g.gacha_id < 60001
          ORDER BY g.start_time DESC
          LIMIT 100
        ''',
      );
    }

    if (tables.contains('campaign_schedule')) {
      await _appendScheduleRows(
        events,
        type: ScheduleEventType.campaign,
        utcOffsetHours: utcOffsetHours,
        sql: '''
          WITH normalized AS (
            SELECT
              id,
              start_time,
              end_time,
              value,
              CASE campaign_category
                WHEN 31 THEN '普通关卡掉落量'
                WHEN 41 THEN '普通关卡玛那掉落量'
                WHEN 32 THEN '困难关卡掉落量'
                WHEN 42 THEN '困难关卡玛那掉落量'
                WHEN 39 THEN '高难关卡掉落量'
                WHEN 49 THEN '高难关卡玛那掉落量'
                WHEN 34 THEN '探索掉落量'
                WHEN 37 THEN '圣迹调查掉落量'
                WHEN 38 THEN '神殿调查掉落量'
                WHEN 45 THEN '地下城玛那掉落量'
                ELSE '报酬加倍'
              END AS category_name
            FROM campaign_schedule
            WHERE campaign_category IN (
              31, 41, 32, 42, 39, 49, 34, 37, 38, 45
            )
              AND lv_to = -1
          ), campaign_lines AS (
            SELECT
              MAX(id) AS id,
              start_time,
              end_time,
              category_name || ' ×' ||
                printf('%g', value / 1000.0) AS detail
            FROM normalized
            GROUP BY start_time, end_time, category_name, value
          )
          SELECT
            CAST(MAX(id) AS TEXT) AS event_key,
            '活动加成' AS title,
            '' AS subtitle,
            GROUP_CONCAT(detail, char(10)) AS details,
            start_time,
            end_time
          FROM campaign_lines
          GROUP BY start_time, end_time
          ORDER BY MAX(id) DESC
          LIMIT 100
        ''',
      );
    }

    if (tables.containsAll({'daily_mission_data', 'mission_reward_data'})) {
      await _appendScheduleRows(
        events,
        type: ScheduleEventType.dailyMission,
        utcOffsetHours: utcOffsetHours,
        sql: '''
          SELECT
            CAST(m.daily_mission_id AS TEXT) AS event_key,
            '每日任务体力' AS title,
            '×' || printf('%g', reward.reward_num / 100.0) AS subtitle,
            m.start_time,
            m.end_time
          FROM daily_mission_data AS m
          INNER JOIN mission_reward_data AS reward
            ON reward.mission_reward_id = m.mission_reward_id
          WHERE reward.reward_type = 6 AND reward.reward_num > 100
          ORDER BY m.start_time DESC
          LIMIT 10
        ''',
      );
    }

    if (tables.containsAll({'login_bonus_data', 'login_bonus_detail'})) {
      await _appendScheduleRows(
        events,
        type: ScheduleEventType.loginBonus,
        utcOffsetHours: utcOffsetHours,
        sql: '''
          SELECT
            CAST(login.login_bonus_id AS TEXT) AS event_key,
            COALESCE(NULLIF(login.name, ''), '登录奖励') AS title,
            CAST(SUM(detail.reward_num) AS TEXT) || ' 宝石' AS subtitle,
            login.start_time,
            login.end_time
          FROM login_bonus_data AS login
          INNER JOIN login_bonus_detail AS detail
            ON detail.login_bonus_id = login.login_bonus_id
          WHERE detail.reward_id = 91002
            AND login.login_bonus_id % 10000 > 2
          GROUP BY login.login_bonus_id
          ORDER BY login.start_time DESC
          LIMIT 10
        ''',
      );
    }

    if (tables.contains('chara_fortune_schedule')) {
      await _appendScheduleRows(
        events,
        type: ScheduleEventType.fortune,
        utcOffsetHours: utcOffsetHours,
        sql: '''
          SELECT CAST(fortune_id AS TEXT) AS event_key,
            COALESCE(NULLIF(name, ''), '兰德索尔杯') AS title,
            '' AS subtitle, start_time, end_time
          FROM chara_fortune_schedule
          ORDER BY fortune_id DESC LIMIT 5
        ''',
      );
    }

    if (tables.contains('tower_schedule')) {
      await _appendScheduleRows(
        events,
        type: ScheduleEventType.tower,
        utcOffsetHours: utcOffsetHours,
        sql: '''
          SELECT CAST(tower_schedule_id AS TEXT) AS event_key,
            '露娜塔' AS title, '' AS subtitle, start_time, end_time
          FROM tower_schedule
          ORDER BY tower_schedule_id DESC LIMIT 10
        ''',
      );
    }

    if (tables.contains('secret_dungeon_schedule')) {
      await _appendScheduleRows(
        events,
        type: ScheduleEventType.specialDungeon,
        utcOffsetHours: utcOffsetHours,
        sql: '''
          SELECT CAST(dungeon_area_id AS TEXT) AS event_key,
            '特别地下城' AS title, '' AS subtitle, start_time, end_time
          FROM secret_dungeon_schedule
          ORDER BY dungeon_area_id DESC LIMIT 10
        ''',
      );
    }

    if (tables.contains('tdf_schedule')) {
      await _appendScheduleRows(
        events,
        type: ScheduleEventType.dimensionalFault,
        utcOffsetHours: utcOffsetHours,
        sql: '''
          SELECT CAST(schedule_id AS TEXT) AS event_key,
            '次元断层' AS title, '' AS subtitle, start_time, end_time
          FROM tdf_schedule
          ORDER BY schedule_id DESC LIMIT 10
        ''',
      );
    }

    final colosseumTable = tables.contains('dome_schedule_data')
        ? 'dome_schedule_data'
        : tables.contains('colosseum_schedule_data')
        ? 'colosseum_schedule_data'
        : null;
    if (colosseumTable != null) {
      await _appendScheduleRows(
        events,
        type: ScheduleEventType.colosseum,
        utcOffsetHours: utcOffsetHours,
        sql:
            '''
          SELECT CAST(schedule_id AS TEXT) AS event_key,
            '斗技场' AS title, '' AS subtitle, start_time, end_time
          FROM $colosseumTable
          ORDER BY schedule_id DESC LIMIT 10
        ''',
      );
    }

    if (tables.contains('abyss_schedule')) {
      await _appendScheduleRows(
        events,
        type: ScheduleEventType.abyss,
        utcOffsetHours: utcOffsetHours,
        sql: '''
          SELECT CAST(abyss_id AS TEXT) AS event_key,
            COALESCE(NULLIF(title, ''), '深渊讨伐战') AS title,
            '' AS subtitle, start_time, end_time
          FROM abyss_schedule
          ORDER BY abyss_id DESC LIMIT 10
        ''',
      );
    }

    if (tables.contains('campaign_freegacha')) {
      await _appendScheduleRows(
        events,
        type: ScheduleEventType.freeGacha,
        utcOffsetHours: utcOffsetHours,
        sql: '''
          SELECT CAST(a.id AS TEXT) AS event_key,
            '免费十连' AS title,
            CASE WHEN COALESCE(b.relation_count, 0) > 0
              THEN '最多 ' || CAST(b.relation_count AS TEXT) || ' 次'
              ELSE '' END AS subtitle,
            a.start_time,
            CASE WHEN b.end_time IS NOT NULL THEN b.end_time
              ELSE a.end_time END AS end_time
          FROM campaign_freegacha AS a
          LEFT JOIN campaign_freegacha AS b ON a.campaign_id = b.relation_id
          WHERE a.freegacha_10 = 1
          ORDER BY a.start_time DESC LIMIT 10
        ''',
      );
    }

    if (tables.contains('clan_battle_schedule')) {
      final clanBossUnitIds =
          tables.containsAll({
            'clan_battle_2_map_data',
            'wave_group_data',
            'enemy_parameter',
          })
          ? '''
            (SELECT GROUP_CONCAT(e.unit_id)
             FROM clan_battle_2_map_data AS map
             JOIN wave_group_data AS wave ON wave.wave_group_id IN (
               map.wave_group_id_1, map.wave_group_id_2,
               map.wave_group_id_3, map.wave_group_id_4,
               map.wave_group_id_5)
             JOIN enemy_parameter AS e ON e.enemy_id = wave.enemy_id_1
             WHERE map.clan_battle_id = schedule.clan_battle_id
               AND map.phase = (
                 SELECT MAX(latest.phase)
                 FROM clan_battle_2_map_data AS latest
                 WHERE latest.clan_battle_id = schedule.clan_battle_id
               )) AS unit_ids,
          '''
          : "'' AS unit_ids,";
      await _appendScheduleRows(
        events,
        type: ScheduleEventType.clanBattle,
        utcOffsetHours: utcOffsetHours,
        sql:
            '''
          SELECT CAST(schedule.clan_battle_id AS TEXT) AS event_key,
            '第' || CAST(schedule.clan_battle_id AS TEXT) || '期公会战'
              AS title,
            '' AS subtitle,
            $clanBossUnitIds
            schedule.start_time,
            schedule.start_time AS end_time
          FROM clan_battle_schedule AS schedule
          ORDER BY schedule.clan_battle_id DESC LIMIT 5
        ''',
      );
    }

    if (tables.containsAll({'unit_profile', 'unit_data'})) {
      await _appendBirthdayEvents(events, utcOffsetHours: utcOffsetHours);
    }

    final uniqueEvents = <String, GameScheduleEvent>{};
    for (final event in events) {
      uniqueEvents['${event.type.index}:${event.id}:${event.startTime.microsecondsSinceEpoch}'] =
          event;
    }
    return uniqueEvents.values.toList(growable: false);
  }

  Future<void> _appendBirthdayEvents(
    List<GameScheduleEvent> target, {
    required int utcOffsetHours,
  }) async {
    final rows =
        await (select(unitProfile).join([
                innerJoin(
                  unitData,
                  unitData.unitId.equalsExp(unitProfile.unitId),
                ),
              ])
              ..where(unitData.unitId.isSmallerThanValue(maxUnitId))
              ..where(unitData.searchAreaWidth.isBiggerThanValue(0))
              ..orderBy([OrderingTerm.asc(unitData.unitId)]))
            .get();

    final byDate = <String, List<int>>{};
    for (final row in rows) {
      final profile = row.readTable(unitProfile);
      final month = int.tryParse(profile.birthMonth ?? '');
      final day = int.tryParse(profile.birthDay ?? '');
      if (month == null ||
          month < 1 ||
          month > 12 ||
          day == null ||
          day < 1 ||
          day > 31) {
        continue;
      }
      byDate
          .putIfAbsent('$month-$day', () => [])
          .add(row.readTable(unitData).unitId);
    }

    final serverNow = DateTime.now().toUtc().add(
      Duration(hours: utcOffsetHours),
    );
    final serverToday = DateTime.utc(
      serverNow.year,
      serverNow.month,
      serverNow.day,
    );
    final lastVisibleDay = serverToday.add(const Duration(days: 7));

    for (final entry in byDate.entries) {
      final parts = entry.key.split('-');
      final month = int.parse(parts[0]);
      final day = int.parse(parts[1]);
      for (final year in [serverToday.year, serverToday.year + 1]) {
        final serverStart = DateTime.utc(year, month, day);
        if (serverStart.isBefore(serverToday) ||
            serverStart.isAfter(lastVisibleDay)) {
          continue;
        }
        target.add(
          GameScheduleEvent(
            id: 'birthday-$year-$month-$day',
            title: '',
            subtitle: '',
            type: ScheduleEventType.birthday,
            startTime: serverStart.subtract(Duration(hours: utcOffsetHours)),
            endTime: serverStart
                .add(const Duration(days: 1))
                .subtract(Duration(hours: utcOffsetHours)),
            unitIds: entry.value,
          ),
        );
      }
    }
  }

  @override
  int get schemaVersion => 1;

  Future<List<int>> getR6Units() async {
    final query = select(rarity6QuestData, distinct: true);
    final result = await query.get();
    return result.map((e) => e.unitId).toList();
  }

  Future<List<int>> getExUnitsList() async {
    final query = select(redeemUnit, distinct: true);
    final result = await query.get();
    return result.map((e) => e.unitId).toList();
  }

  Future<UnitDataData> getUnitData(int unitId) =>
      (select(unitData)..where((t) => t.unitId.equals(unitId))).getSingle();

  Future<List<UnitDataData>> getUnitsData({
    UnitRankType? type,
    int? limit,
    bool? isDesc,
    UnitSearchData? searchData,
  }) {
    var sql =
        select(unitData).join([
            innerJoin(
              unitProfile,
              unitProfile.unitId.equalsExp(unitData.unitId),
            ),
            innerJoin(unitTalent, unitTalent.unitId.equalsExp(unitData.unitId)),
          ])
          ..where(unitData.searchAreaWidth.isBiggerThanValue(0))
          ..where(unitData.unitId.isSmallerThanValue(maxUnitId));

    final orderMode = isDesc == null || isDesc == true
        ? OrderingMode.desc
        : OrderingMode.asc;
    switch (type) {
      case UnitRankType.lastUpdate:
        sql = sql
          ..orderBy([
            OrderingTerm(expression: unitData.startTime, mode: orderMode),
          ]);
      case UnitRankType.unitId:
        sql = sql
          ..orderBy([
            OrderingTerm(expression: unitData.unitId, mode: orderMode),
          ]);
      case UnitRankType.age:
        sql = sql
          ..orderBy([
            OrderingTerm(
              expression: unitProfile.age.cast<int>(),
              mode: orderMode,
            ),
          ]);
      case UnitRankType.height:
        sql = sql
          ..orderBy([
            OrderingTerm(
              expression: unitProfile.height.cast<int>(),
              mode: orderMode,
            ),
          ]);
      case UnitRankType.weight:
        sql = sql
          ..orderBy([
            OrderingTerm(
              expression: unitProfile.weight.cast<int>(),
              mode: orderMode,
            ),
          ]);
      case UnitRankType.birthDay:
        sql = sql
          ..orderBy([
            OrderingTerm(
              expression: unitProfile.birthMonth.cast<int>(),
              mode: orderMode,
            ),
            OrderingTerm(
              expression: unitProfile.birthDay.cast<int>(),
              mode: orderMode,
            ),
          ]);
      case UnitRankType.searchAreaWidth:
        sql = sql
          ..orderBy([
            OrderingTerm(expression: unitData.searchAreaWidth, mode: orderMode),
          ]);
      case null:
        break;
    }
    if (limit != null && limit > 0) {
      sql = sql..limit(limit);
    }
    if (searchData != null) {
      if (searchData.unitId != null) {
        final inputId = searchData.unitId!;
        final idString = inputId.toString();
        if (idString.length == 4) {
          // 4位数：后面加01
          sql = sql..where(unitData.unitId.equals(int.parse('${idString}01')));
        } else if (idString.length > 4) {
          sql = sql..where(unitData.unitId.equals(inputId));
        } else {
          // 小于4位数：生成两个数字，一个补0到四位数，一个补9
          final startId = int.parse(idString.padRight(4, '0')) * 100 + 1;
          final endId = int.parse(idString.padRight(4, '9')) * 100 + 1;
          sql = sql
            ..where(
              unitData.unitId.isBetween(Constant(startId), Constant(endId)),
            );
        }
      }
      if (searchData.unitName != null && searchData.unitName!.isNotEmpty) {
        sql = sql..where(unitData.unitName.like('%${searchData.unitName!}%'));
      }
      if (searchData.searchAreaWidth != null) {
        final range = searchData.searchAreaWidth!.range;
        sql = sql
          ..where(
            unitData.searchAreaWidth.isBetween(
              Constant(range.$1),
              Constant(range.$2),
            ),
          );
      }
      if (searchData.atkType != null) {
        sql = sql..where(unitData.atkType.equals(searchData.atkType!.value));
      }
      if (searchData.isR6 != null) {
        if (searchData.isR6 == true) {
          sql = sql..where(unitData.unitId.isIn(r6Units));
        } else {
          sql = sql..where(unitData.unitId.isNotIn(r6Units));
        }
      }
      if (searchData.hasUnique1 == true) {
        sql = sql..where(unitData.unitId.isIn(unique1Units));
      }

      if (searchData.hasUnique2 == true) {
        sql = sql..where(unitData.unitId.isIn(unique2Units));
      }
      if (searchData.hasUnique1Sp) {
        sql = sql..where(unitData.unitId.isIn(_unique1SpUnits));
      }
      if (searchData.talent != null) {
        sql = sql..where(unitTalent.talentId.equals(searchData.talent!.value));
      }
      if (searchData.role case final role?) {
        sql = sql..where(unitData.unitId.isIn(_unitsByRole[role.value] ?? {}));
      }
    }
    return sql.get().then(
      (rows) => rows.map((row) => row.readTable(unitData)).toList(),
    );
  }

  Future<UnitInfo?> getUnitInfo(int unitId) async {
    final u = unitProfile; // 表 getter：unit_profile
    final d = unitData; // 表 getter：unit_data
    final a = actualUnitBackground; // 表 getter：actual_unit_background
    final t = unitTalent; // 表 getter：unit_talent
    final limitTypeExpr =
        CaseWhenExpression(
              cases: [
                CaseWhen(d.isLimited.equals(0), then: Constant(1)),
                CaseWhen(
                  d.isLimited.equals(1) & d.rarity.equals(3),
                  then: Constant(2),
                ),
                CaseWhen(
                  d.isLimited.equals(1) & d.rarity.equals(1),
                  then: Constant(3),
                ),
                CaseWhen(d.isLimited.equals(1), then: Constant(4)),
              ],
              orElse: const Constant(0),
            )
            as Expression<int>;
    final join = selectOnly(u)
      ..addColumns([
        u.unitId, // 0
        d.unitName, // 1
        d.kana, // 2
        d.rarity, // 3
        u.age, // 4  (TEXT, Dart里转int)
        u.guild, // 5
        u.race, // 6
        u.voice, // 7
        u.bloodType, // 8
        u.favorite, // 9
        u.catchCopy, // 10
        u.selfText, // 11
        u.height, // 12 (TEXT->int)
        u.weight, // 13 (TEXT->int)
        u.birthMonth, // 14 (TEXT->int)
        u.birthDay, // 15 (TEXT->int)
        d.searchAreaWidth, // 16
        d.atkType, // 17
        d.comment, // 18
        d.startTime, // 19
        a.unitName, // 20
        d.cutin1Star6, // 21
        limitTypeExpr, // 22
        d.normalAtkCastTime, // 23
        t.talentId, // 24
      ])
      ..join([
        leftOuterJoin(d, d.unitId.equalsExp(u.unitId)),
        leftOuterJoin(
          a,
          ((a.unitId - d.unitId).abs().isSmallerThan(Constant(100))),
        ),
        leftOuterJoin(t, t.unitId.equalsExp(u.unitId)),
      ])
      ..where(d.unitId.equals(unitId))
      ..limit(1);

    final row = await join.getSingleOrNull();
    if (row == null) return null;
    final roleId = await getUnitRoleId(unitId);

    final info = UnitInfo(
      unitId: row.read(u.unitId)!,
      unitName: row.read(d.unitName) ?? '', // 某些库名字来自 UnitData
      kana: row.read(d.kana) ?? '',
      rarity: row.read(d.rarity),
      ageInt: toIntOrNull(row.read(u.age)),
      guild: row.read(u.guild),
      race: row.read(u.race),
      voice: row.read(u.voice),
      bloodType: row.read(u.bloodType),
      favorite: row.read(u.favorite),
      catchCopy: row.read(u.catchCopy),
      selfText: row.read(u.selfText),
      heightInt: toIntOrNull(row.read(u.height)),
      weightInt: toIntOrNull(row.read(u.weight)),
      birthMonthInt: toIntOrNull(row.read(u.birthMonth)),
      birthDayInt: toIntOrNull(row.read(u.birthDay)),
      searchAreaWidth: row.read(d.searchAreaWidth),
      atkType: row.read(d.atkType),
      intro: row.read(d.comment) ?? '......',
      unitStartTime: row.read(d.startTime) ?? '2015/04/01',
      actualName: row.read(a.unitName) ?? '',
      cutin1Star6: row.read(d.cutin1Star6),
      limitType: row.read(limitTypeExpr),
      normalAtkCastTime: row.read(d.normalAtkCastTime) ?? 0.0,
      talentId: row.read(t.talentId) ?? 0,
      unitRoleId: roleId,
    );

    if (kannaIds.contains(info.unitId)) {
      info.limitType = 2;
    } else if (exCharacter.contains(info.unitId)) {
      info.limitType = 4;
    }

    return info;
  }

  Future<int> getUnitRoleId(int unitId) async {
    if (!(await _databaseTables()).contains('unit_role_data')) return 0;
    final row =
        await (select(unitRoleData)
              ..where((table) => table.unitId.equals(unitId))
              ..limit(1))
            .getSingleOrNull();
    return row?.unitRoleId ?? 0;
  }

  // ORM：按 id 查询
  Future<UnitProfileData?> getUnitById(int id) => (select(
    unitProfile,
  )..where((t) => t.unitId.equals(id))).getSingleOrNull();

  Future<int> getMaxUniqueEquipLv(int slot) async {
    final maxExpr = uniqueEquipmentEnhanceData.enhanceLevel.max();

    final query = selectOnly(uniqueEquipmentEnhanceData)
      ..addColumns([maxExpr])
      ..where(uniqueEquipmentEnhanceData.equipSlot.equals(slot));

    final row = await query.getSingleOrNull();

    final maxValue = row?.read(maxExpr);

    return maxValue ?? 1;
  }

  Future<UnitSkillDataData?> getUnitSkills(int unitId) => (select(
    unitSkillData,
  )..where((t) => t.unitId.equals(unitId))).getSingleOrNull();

  Future<SkillDataData?> getSkill(int skillId) => (select(
    skillData,
  )..where((t) => t.skillId.equals(skillId))).getSingleOrNull();

  Future<List<SkillActionInfo>> getSkillActions(
    List<int> actionIds, {
    bool isRfSkill = true,
    bool isOtherRfSkill = true,
  }) async {
    final validActionIds = actionIds.where((id) => id != 0).toList();
    if (validActionIds.isEmpty) return [];
    final query =
        select(skillAction).join([
            leftOuterJoin(
              ailmentData,
              (skillAction.actionType.equalsExp(ailmentData.ailmentAction) &
                  ((skillAction.actionDetail1.equalsExp(
                        ailmentData.ailmentDetail1,
                      )) |
                      ailmentData.ailmentDetail1.equals(-1))),
            ),
          ])
          ..where(skillAction.actionId.isIn(validActionIds.toSet().toList()))
          ..addColumns([ailmentData.ailmentName]);

    final result = await query.get();

    final actions = result.map((row) {
      final sa = row.readTable(skillAction);
      return SkillActionInfo(
        actionId: sa.actionId,
        classId: sa.classId,
        actionType: sa.actionType,
        actionDetail1: sa.actionDetail1,
        actionDetail2: sa.actionDetail2,
        actionDetail3: sa.actionDetail3,
        actionValue1: sa.actionValue1,
        actionValue2: sa.actionValue2,
        actionValue3: sa.actionValue3,
        actionValue4: sa.actionValue4,
        actionValue5: sa.actionValue5,
        actionValue6: sa.actionValue6,
        actionValue7: sa.actionValue7,
        targetAssignment: sa.targetAssignment,
        targetArea: sa.targetArea,
        targetRange: sa.targetRange,
        targetType: sa.targetType,
        targetNumber: sa.targetNumber,
        targetCount: sa.targetCount,
        ailmentName: row.read(ailmentData.ailmentName) ?? '',
        isRfSkill: isRfSkill,
        isOtherRfSkill: isOtherRfSkill,
        description: sa.description,
        levelUpDisp: sa.levelUpDisp,
      );
    });
    final actionById = {for (final action in actions) action.actionId: action};

    // SQLite does not preserve the order of values in an IN expression. Skill
    // action dependencies refer to their declared order, so restore it here.
    return [for (final actionId in validActionIds) ?actionById[actionId]];
  }

  Future<List<UnitAttackPatternData>> getAttackPattern(int unitId) async {
    final query = select(unitAttackPattern)
      ..where((t) => t.unitId.equals(unitId));
    return query.get();
  }

  Future<SpSkillLabelDataData?> getSpSkillLabel(int unitId) async {
    if (!(await _databaseTables()).contains(spSkillLabelData.tableName)) {
      return null;
    }
    return (select(spSkillLabelData)
          ..where((table) => table.unitId.equals(unitId)))
        .getSingleOrNull();
  }

  Future<UnitSkillDataRFData?> getRfSkillId(int skillId) async {
    final query = select(unitSkillDataRF)
      ..where((t) => t.skillId.equals(skillId));
    return query.getSingleOrNull();
  }

  Future<List<UnitUniqueEquipmentData>> getallUniqueEquip({
    int slot = 1,
  }) async {
    return (select(unitUniqueEquipment)
          ..where(
            (t) => CustomExpression<int>(
              '${unitUniqueEquipment.tableName}.${unitUniqueEquipment.equipId.name} % 10',
            ).equals(slot),
          )
          ..orderBy([
            (t) => OrderingTerm(expression: t.equipId, mode: OrderingMode.desc),
          ]))
        .get();
  }

  Future<List<UniqueEquipListItem>> getUniqueEquipList({
    String search = '',
    int slot = 0,
    int unitId = 0,
  }) async {
    final keyword = '%${search.trim()}%';
    final limitType =
        CaseWhenExpression(
              cases: [
                CaseWhen(unitData.isLimited.equals(0), then: const Constant(1)),
                CaseWhen(unitData.rarity.equals(3), then: const Constant(2)),
                CaseWhen(unitData.rarity.equals(1), then: const Constant(3)),
              ],
              orElse: const Constant(4),
            )
            as Expression<int>;
    final rowId = CustomExpression<int>(
      '${unitUniqueEquipment.tableName}.rowid',
    );
    final query = selectOnly(unitUniqueEquipment)
      ..addColumns([
        uniqueEquipmentData.equipmentId,
        uniqueEquipmentData.equipmentName,
        uniqueEquipmentData.description,
        unitData.unitId,
        unitData.unitName,
        unitUniqueEquipment.equipSlot,
        unitData.searchAreaWidth,
        unitData.atkType,
        limitType,
        unitTalent.talentId,
        unitRoleData.unitRoleId,
      ])
      ..join([
        innerJoin(
          unitData,
          unitData.unitId.equalsExp(unitUniqueEquipment.unitId),
        ),
        innerJoin(
          uniqueEquipmentData,
          uniqueEquipmentData.equipmentId.equalsExp(
            unitUniqueEquipment.equipId,
          ),
        ),
        leftOuterJoin(unitTalent, unitTalent.unitId.equalsExp(unitData.unitId)),
        leftOuterJoin(
          unitRoleData,
          unitRoleData.unitId.equalsExp(unitData.unitId),
        ),
      ])
      ..orderBy([
        OrderingTerm.desc(unitUniqueEquipment.equipSlot),
        OrderingTerm.desc(rowId),
      ]);
    if (keyword != '%%') {
      query.where(
        uniqueEquipmentData.equipmentName.like(keyword) |
            unitData.unitName.like(keyword),
      );
    }
    if (slot != 0) {
      query.where(unitUniqueEquipment.equipSlot.equals(slot));
    }
    if (unitId != 0) {
      query.where(unitData.unitId.equals(unitId));
    }
    final rows = await query.get();

    return rows
        .map(
          (row) => UniqueEquipListItem(
            equipmentId: row.read(uniqueEquipmentData.equipmentId) ?? 0,
            equipmentName: row.read(uniqueEquipmentData.equipmentName) ?? '',
            description: row.read(uniqueEquipmentData.description) ?? '',
            unitId: row.read(unitData.unitId) ?? 0,
            unitName: row.read(unitData.unitName) ?? '',
            equipSlot: row.read(unitUniqueEquipment.equipSlot) ?? 0,
            searchAreaWidth: row.read(unitData.searchAreaWidth) ?? 0,
            atkType: row.read(unitData.atkType) ?? 0,
            limitType: row.read(limitType) ?? 4,
            talentId: row.read(unitTalent.talentId) ?? 0,
            roleId: row.read(unitRoleData.unitRoleId) ?? 0,
          ),
        )
        .toList(growable: false);
  }

  Future<List<DeepZoneQuest>> getDeepZoneQuests(int talentId) async {
    final talentExpression = CustomExpression<int>(
      '${talentQuestData.tableName}.${talentQuestData.areaId.name} / 1000 % 10',
    );
    final quests =
        await (select(talentQuestData)
              ..where((_) => talentExpression.equals(talentId))
              ..orderBy([(row) => OrderingTerm.desc(row.questId)]))
            .get();
    if (quests.isEmpty) return const [];

    final stageByRewardGroup = {
      for (final quest in quests) quest.clearRewardGroup: quest.questId % 1000,
    };
    final rewardGroupIds = stageByRewardGroup.keys.toList(growable: false);
    final rewardRows01 = await (select(
      talentQuestClearReward01,
    )..where((row) => row.rewardGroupId.isIn(rewardGroupIds))).get();
    final rewardRows02 = await (select(
      talentQuestClearReward02,
    )..where((row) => row.rewardGroupId.isIn(rewardGroupIds))).get();
    final rewardRows03 = await (select(
      talentQuestClearReward03,
    )..where((row) => row.rewardGroupId.isIn(rewardGroupIds))).get();
    final rewardRows04 = await (select(
      talentQuestClearReward04,
    )..where((row) => row.rewardGroupId.isIn(rewardGroupIds))).get();
    final rewardRows05 = await (select(
      talentQuestClearReward05,
    )..where((row) => row.rewardGroupId.isIn(rewardGroupIds))).get();
    final rewardsByStage = <int, (int, int)>{};

    void mergeReward(int rewardGroupId, int rewardNum2, int rewardNum3) {
      final stage = stageByRewardGroup[rewardGroupId];
      if (stage == null) return;
      final previous = rewardsByStage[stage] ?? (0, 0);
      rewardsByStage[stage] = (
        previous.$1 > rewardNum2 ? previous.$1 : rewardNum2,
        previous.$2 > rewardNum3 ? previous.$2 : rewardNum3,
      );
    }

    for (final reward in rewardRows01) {
      mergeReward(reward.rewardGroupId, reward.rewardNum2, reward.rewardNum3);
    }
    for (final reward in rewardRows02) {
      mergeReward(reward.rewardGroupId, reward.rewardNum2, reward.rewardNum3);
    }
    for (final reward in rewardRows03) {
      mergeReward(reward.rewardGroupId, reward.rewardNum2, reward.rewardNum3);
    }
    for (final reward in rewardRows04) {
      mergeReward(reward.rewardGroupId, reward.rewardNum2, reward.rewardNum3);
    }
    for (final reward in rewardRows05) {
      mergeReward(reward.rewardGroupId, reward.rewardNum2, reward.rewardNum3);
    }

    final waveIds = quests.map((quest) => quest.waveGroupId1).toSet();
    final waves = await (select(
      talentQuestWaveGroupData,
    )..where((row) => row.waveGroupId.isIn(waveIds))).get();
    final waveById = {for (final wave in waves) wave.waveGroupId: wave};
    final enemyIds = waves
        .expand(
          (wave) => [
            wave.enemyId1,
            wave.enemyId2,
            wave.enemyId3,
            wave.enemyId4,
            wave.enemyId5,
          ],
        )
        .where((enemyId) => enemyId != 0)
        .toSet();
    final enemyRows = enemyIds.isEmpty
        ? const <TalentQuestEnemyParameterData>[]
        : await (select(
            talentQuestEnemyParameter,
          )..where((row) => row.enemyId.isIn(enemyIds))).get();
    final unitIdByEnemyId = {
      for (final enemy in enemyRows) enemy.enemyId: enemy.unitId,
    };

    return [
      for (final quest in quests)
        DeepZoneQuest(
          questId: quest.questId,
          talentId: talentId,
          questName: quest.questName,
          stellarShardCount: rewardsByStage[quest.questId % 1000]?.$1 ?? 0,
          crystalBallCount: rewardsByStage[quest.questId % 1000]?.$2 ?? 0,
          enemies: [
            if (waveById[quest.waveGroupId1] case final wave?)
              for (final enemyId in [
                wave.enemyId1,
                wave.enemyId2,
                wave.enemyId3,
                wave.enemyId4,
                wave.enemyId5,
              ])
                if (unitIdByEnemyId[enemyId] case final unitId?)
                  DeepZoneEnemy(enemyId: enemyId, unitId: unitId),
          ],
        ),
    ];
  }

  Future<List<BattleEffectData>> getBattleEffects(
    BattleEffectType type,
    int questId,
  ) async {
    if (type == BattleEffectType.mirage) return const [];
    final tableName = switch (type) {
      BattleEffectType.talentQuest => talentQuestBattleEffect.tableName,
      BattleEffectType.abyss => abyssBattleEffect.tableName,
      BattleEffectType.mirage => '',
    };
    if (!(await _databaseTables()).contains(tableName)) return const [];
    return switch (type) {
      BattleEffectType.talentQuest => [
        for (final effect
            in await (select(talentQuestBattleEffect)
                  ..where((row) => row.questId.equals(questId))
                  ..orderBy([(row) => OrderingTerm.asc(row.id)]))
                .get())
          BattleEffectData(
            id: effect.id,
            name: effect.effectName,
            description: effect.description,
            iconName: effect.iconName,
          ),
      ],
      BattleEffectType.abyss => [
        for (final effect
            in await (select(abyssBattleEffect)
                  ..where((row) => row.questId.equals(questId))
                  ..orderBy([(row) => OrderingTerm.asc(row.id)]))
                .get())
          BattleEffectData(
            id: effect.id,
            name: effect.effectName,
            description: effect.description,
            iconName: effect.iconName,
          ),
      ],
      BattleEffectType.mirage => const [],
    };
  }

  /// Returns the enemies injected into a battle to execute its extra effects.
  ///
  /// The localized `*_battle_effect` tables are display summaries only. The
  /// actual battle setup is stored in `extra_effect_data`, keyed by the wave
  /// group and pointing at otherwise invisible enemy parameters.
  Future<List<int>> getBattleEffectEnemyIds(
    BattleEffectType type,
    int questId,
  ) async {
    final tables = await _databaseTables();
    if (!tables.contains('extra_effect_data')) return const [];

    final waveGroupIds = <int>[];
    late final int contentType;
    switch (type) {
      case BattleEffectType.talentQuest:
        contentType = 43;
        if (!tables.contains('talent_quest_data')) return const [];
        final quest = await (select(
          talentQuestData,
        )..where((row) => row.questId.equals(questId))).getSingleOrNull();
        if (quest != null && quest.waveGroupId1 != 0) {
          waveGroupIds.add(quest.waveGroupId1);
        }
      case BattleEffectType.abyss:
        contentType = 47;
        if (!tables.contains('abyss_boss_data')) return const [];
        final boss = await (select(
          abyssBossData,
        )..where((row) => row.bossId.equals(questId))).getSingleOrNull();
        if (boss != null && boss.waveGroupId != 0) {
          waveGroupIds.add(boss.waveGroupId);
        }
      case BattleEffectType.mirage:
        if (!tables.containsAll({
          'mirage_floor_quest',
          'mirage_nemesis_quest',
        })) {
          return const [];
        }
        final quest = await customSelect(
          'SELECT wave_group_id, 54 AS content_type '
          'FROM mirage_floor_quest WHERE quest_id = ? '
          'UNION ALL '
          'SELECT wave_group_id, 55 AS content_type '
          'FROM mirage_nemesis_quest WHERE quest_id = ? '
          'LIMIT 1',
          variables: [Variable<int>(questId), Variable<int>(questId)],
        ).getSingleOrNull();
        if (quest == null) return const [];
        final waveGroupId = quest.read<int>('wave_group_id');
        if (waveGroupId != 0) waveGroupIds.add(waveGroupId);
        contentType = quest.read<int>('content_type');
    }
    if (waveGroupIds.isEmpty) return const [];

    final placeholders = List.filled(waveGroupIds.length, '?').join(', ');
    final rows = await customSelect(
      'SELECT enemy_id_1, enemy_id_2, enemy_id_3, enemy_id_4, enemy_id_5 '
      'FROM extra_effect_data '
      'WHERE target_value_1 IN ($placeholders) AND content_type = ?',
      variables: [
        ...waveGroupIds.map(Variable<int>.new),
        Variable<int>(contentType),
      ],
    ).get();
    final result = <int>{};
    for (final row in rows) {
      for (var index = 1; index <= 5; index++) {
        final enemyId = (row.data['enemy_id_$index'] as num?)?.toInt() ?? 0;
        if (enemyId != 0) result.add(enemyId);
      }
    }
    return result.toList(growable: false);
  }

  Future<List<BattleQueryGroup>> getBattleQueryGroups(BattleQueryType type) =>
      switch (type) {
        BattleQueryType.dungeon => _getDungeonBossGroups(),
        BattleQueryType.remembrance => _getRemembranceGroups(),
        BattleQueryType.abyss => _getAbyssGroups(),
      };

  Future<List<BattleQueryGroup>> _getDungeonBossGroups() async {
    final tables = await _databaseTables();
    if (!tables.containsAll({
      'dungeon_area',
      'dungeon_quest_data',
      'wave_group_data',
      'enemy_parameter',
    })) {
      return const [];
    }
    final quests = await select(dungeonQuestData).get();
    final finalQuests = <int, DungeonQuestDataData>{};
    for (final quest in quests) {
      final previous = finalQuests[quest.dungeonAreaId];
      if (previous == null || quest.floorNum > previous.floorNum) {
        finalQuests[quest.dungeonAreaId] = quest;
      }
    }
    if (finalQuests.isEmpty) return const [];
    final finalQuestIds = finalQuests.values
        .map((quest) => quest.questId)
        .toSet();
    final waveIdsByQuest = <int, List<int>>{
      for (final quest in finalQuests.values)
        quest.questId: [if (quest.waveGroupId != 0) quest.waveGroupId],
    };
    if (tables.contains('dungeon_special_battle')) {
      final battles =
          await (select(dungeonSpecialBattle)
                ..where((row) => row.questId.isIn(finalQuestIds))
                ..orderBy([(row) => OrderingTerm.asc(row.specialBattleId)]))
              .get();
      for (final battle in battles) {
        final waveIds = waveIdsByQuest[battle.questId];
        if (waveIds != null && !waveIds.contains(battle.waveGroupId)) {
          waveIds.add(battle.waveGroupId);
        }
      }
    }
    if (tables.contains('dungeon_pattern_battle')) {
      final battles =
          await (select(dungeonPatternBattle)
                ..where((row) => row.questId.isIn(finalQuestIds))
                ..orderBy([(row) => OrderingTerm.asc(row.id)]))
              .get();
      for (final battle in battles) {
        final waveIds = waveIdsByQuest[battle.questId];
        if (waveIds != null && !waveIds.contains(battle.waveGroupId)) {
          waveIds.add(battle.waveGroupId);
        }
      }
    }
    final allWaveIds = waveIdsByQuest.values.expand((ids) => ids).toSet();
    final waves = await (select(
      waveGroupData,
    )..where((row) => row.waveGroupId.isIn(allWaveIds))).get();
    final wavesById = {for (final wave in waves) wave.waveGroupId: wave};
    final enemyIds = waves.expand(_waveEnemyIds).toSet();
    final enemyRows = await (select(
      enemyParameter,
    )..where((row) => row.enemyId.isIn(enemyIds))).get();
    final enemiesById = {for (final enemy in enemyRows) enemy.enemyId: enemy};
    final weaknessByEnemyId = await _battleWeaknesses(enemyIds, tables);
    final areaRows = await (select(
      dungeonArea,
    )..where((row) => row.dungeonAreaId.isIn(finalQuests.keys))).get();
    final areasById = {for (final area in areaRows) area.dungeonAreaId: area};
    final difficultyQuests = finalQuests.values.toList()
      ..sort((a, b) => a.dungeonAreaId.compareTo(b.dungeonAreaId));
    final difficultyByArea = <int, ({String label, List<String> aliases})>{
      for (var index = 0; index < difficultyQuests.length; index++)
        difficultyQuests[index].dungeonAreaId: _dungeonDifficulty(index),
    };
    final sortedQuests = difficultyQuests.toList()
      ..sort((a, b) => b.dungeonAreaId.compareTo(a.dungeonAreaId));
    return [
      for (final quest in sortedQuests)
        if (areasById[quest.dungeonAreaId] case final area?)
          BattleQueryGroup(
            id: quest.dungeonAreaId,
            name: area.dungeonName,
            subtitle: difficultyByArea[quest.dungeonAreaId]!.label,
            aliases: difficultyByArea[quest.dungeonAreaId]!.aliases,
            stages: _dungeonFormStages(
              quest: quest,
              difficulty: difficultyByArea[quest.dungeonAreaId]!,
              waveIds: waveIdsByQuest[quest.questId] ?? const [],
              wavesById: wavesById,
              enemiesById: enemiesById,
              weaknessByEnemyId: weaknessByEnemyId,
            ),
          ),
    ];
  }

  Future<List<BattleQueryGroup>> _getRemembranceGroups() async {
    final tables = await _databaseTables();
    if (!tables.containsAll({
      'mirage_floor_quest',
      'mirage_floor_quest_display',
      'mirage_floor_setting',
      'mirage_nemesis_area',
      'mirage_nemesis_quest',
      'mirage_nemesis_quest_display',
      'mirage_wave_group_data',
      'mirage_enemy_parameter',
    })) {
      return const [];
    }
    final floorRows = [
      for (final row
          in await customSelect('''
            SELECT q.quest_id, q.wave_group_id, d.quest_name, s.floor_num,
                   e.enemy_id, e.unit_id, e.name AS enemy_name, e.level, e.hp
            FROM mirage_floor_quest AS q
            JOIN mirage_floor_quest_display AS d USING (quest_id)
            JOIN mirage_floor_setting AS s USING (quest_id)
            JOIN mirage_wave_group_data AS w
              ON w.wave_group_id = q.wave_group_id
            JOIN mirage_enemy_parameter AS e ON e.enemy_id = w.enemy_id_1
            ORDER BY s.floor_num DESC
          ''').get())
        row.data,
    ];
    final nemesisRows = [
      for (final row
          in await customSelect('''
            SELECT q.quest_id, q.nemesis_id, q.area_level,
                   q.wave_group_id, q.release_time, d.quest_name,
                   a.nemesis_area_name,
                   e.enemy_id, e.unit_id, e.name AS enemy_name, e.level, e.hp
            FROM mirage_nemesis_quest AS q
            JOIN mirage_nemesis_quest_display AS d USING (quest_id)
            JOIN mirage_nemesis_area AS a USING (nemesis_id)
            JOIN mirage_wave_group_data AS w
              ON w.wave_group_id = q.wave_group_id
            JOIN mirage_enemy_parameter AS e ON e.enemy_id = w.enemy_id_1
            ORDER BY a.release_time DESC, q.area_level DESC
          ''').get())
        row.data,
    ];
    final enemyIds = {
      for (final row in [...floorRows, ...nemesisRows]) _rowInt(row, 'enemy_id'),
    }..remove(0);
    final weaknessByEnemyId = await _battleWeaknesses(enemyIds, tables);

    BattleQueryStage stageFromRow(
      Map<String, Object?> row, {
      required int floor,
    }) {
      final questId = _rowInt(row, 'quest_id');
      final enemyId = _rowInt(row, 'enemy_id');
      return BattleQueryStage(
        id: questId,
        bossKey: questId,
        bossName: row['quest_name'] as String? ?? '第$floor层',
        label: '第$floor层',
        difficulty: floor,
        effectQuestId: questId,
        enemies: [
          _battleEnemy(
            enemyId: enemyId,
            unitId: _rowInt(row, 'unit_id'),
            name: row['enemy_name'] as String? ?? '',
            level: _rowInt(row, 'level'),
            hp: _rowInt(row, 'hp'),
            type: EnemyType.mirage,
            weaknessTalentIds: weaknessByEnemyId[enemyId] ?? const [],
          ),
        ],
      );
    }

    final groups = <BattleQueryGroup>[];
    if (floorRows.isNotEmpty) {
      final stages = [
        for (final row in floorRows)
          stageFromRow(row, floor: _rowInt(row, 'floor_num')),
      ];
      groups.add(
        BattleQueryGroup(
          id: 75000000,
          name: _mirageAreaName(stages.first.bossName),
          subtitle: '追忆战 · 极 · ${stages.length}层',
          aliases: [
            '极',
            '追忆战',
            for (final row in floorRows) row['enemy_name'] as String? ?? '',
          ],
          stages: stages,
        ),
      );
    }

    final rowsByNemesis = <int, List<Map<String, Object?>>>{};
    for (final row in nemesisRows) {
      rowsByNemesis
          .putIfAbsent(_rowInt(row, 'nemesis_id'), () => [])
          .add(row);
    }
    for (final entry in rowsByNemesis.entries) {
      final stages = [
        for (final row in entry.value)
          stageFromRow(row, floor: _rowInt(row, 'area_level')),
      ];
      groups.add(
        BattleQueryGroup(
          id: 76000000 + entry.key,
          name:
              entry.value.first['nemesis_area_name'] as String? ??
              _mirageAreaName(stages.first.bossName),
          subtitle: '追忆战 · 霸 · ${stages.length}层',
          aliases: [
            '霸',
            '追忆战霸',
            for (final row in entry.value) row['enemy_name'] as String? ?? '',
          ],
          stages: stages,
        ),
      );
    }
    return groups;
  }

  Future<List<BattleQueryGroup>> _getAbyssGroups() async {
    final tables = await _databaseTables();
    if (!tables.containsAll({
      'abyss_schedule',
      'abyss_boss_data',
      'abyss_wave_group_data',
      'abyss_enemy_parameter',
    })) {
      return const [];
    }
    final scheduleRows = await (select(
      abyssSchedule,
    )..orderBy([(row) => OrderingTerm.desc(row.startTime)])).get();
    final bossRows =
        await (select(abyssBossData)..orderBy([
              (row) => OrderingTerm.desc(row.abyssId),
              (row) => OrderingTerm.asc(row.bossId),
            ]))
            .get();
    final waveIds = bossRows.map((row) => row.waveGroupId).toSet();
    final waveRows = await (select(
      abyssWaveGroupData,
    )..where((row) => row.waveGroupId.isIn(waveIds))).get();
    final enemyIds = waveRows.expand(_abyssWaveEnemyIds).toSet();
    final enemyRows = await (select(
      abyssEnemyParameter,
    )..where((row) => row.enemyId.isIn(enemyIds))).get();
    final enemies = {for (final row in enemyRows) row.enemyId: row};
    final weaknessByEnemyId = await _battleWeaknesses(enemyIds, tables);
    final waves = {for (final row in waveRows) row.waveGroupId: row};
    final bossesByAbyss = <int, List<AbyssBossDataData>>{};
    for (final boss in bossRows) {
      bossesByAbyss.putIfAbsent(boss.abyssId, () => []).add(boss);
    }
    return [
      for (final schedule in scheduleRows)
        if (bossesByAbyss[schedule.abyssId] case final bosses?)
          BattleQueryGroup(
            id: schedule.abyssId,
            name: schedule.title,
            subtitle: _battleDateRange(schedule.startTime, schedule.endTime),
            aliases: [
              schedule.startTime,
              schedule.endTime,
              schedule.abyssId.toString(),
            ],
            talentIds: [if (schedule.talentId != 0) schedule.talentId],
            stages: [
              for (final boss in bosses)
                BattleQueryStage(
                  id: boss.bossId,
                  bossKey: (boss.bossId ~/ 100) % 10,
                  bossName:
                      _abyssBossName(boss, waves, enemies) ??
                      'Boss ${(boss.bossId ~/ 100) % 10}',
                  label: _standardDifficulty(boss.difficulty),
                  difficulty: boss.difficulty,
                  effectQuestId: boss.bossId,
                  enemies: [
                    if (waves[boss.waveGroupId] case final wave?)
                      for (final enemyId in _abyssWaveEnemyIds(wave))
                        if (enemies[enemyId] case final enemyRow?)
                          _battleEnemy(
                            enemyId: enemyRow.enemyId,
                            unitId: enemyRow.unitId,
                            name: enemyRow.name,
                            level: enemyRow.level,
                            hp: enemyRow.hp,
                            type: EnemyType.abyss,
                            weaknessTalentIds:
                                weaknessByEnemyId[enemyRow.enemyId] ?? const [],
                          ),
                  ],
                ),
            ],
          ),
    ];
  }

  List<BattleQueryStage> _dungeonFormStages({
    required DungeonQuestDataData quest,
    required ({String label, List<String> aliases}) difficulty,
    required List<int> waveIds,
    required Map<int, WaveGroupDataData> wavesById,
    required Map<int, EnemyParameterData> enemiesById,
    required Map<int, List<int>> weaknessByEnemyId,
  }) {
    final forms = <({int waveId, List<BattleQueryEnemy> enemies})>[];
    final signatures = <String>{};
    for (final waveId in waveIds) {
      final wave = wavesById[waveId];
      if (wave == null) continue;
      final enemies = _uniqueBattleEnemies([
        for (final enemyId in _waveEnemyIds(wave))
          if (enemiesById[enemyId] case final enemy?)
            _battleEnemy(
              enemyId: enemy.enemyId,
              unitId: enemy.unitId,
              name: enemy.name,
              level: enemy.level,
              hp: enemy.hp,
              type: EnemyType.normal,
              weaknessTalentIds:
                  weaknessByEnemyId[enemy.enemyId] ?? const [],
            ),
      ]);
      if (enemies.isEmpty) continue;
      final signature = enemies.map((enemy) => enemy.enemyId).join(',');
      if (signatures.add(signature)) {
        forms.add((waveId: waveId, enemies: enemies));
      }
    }
    final nameCounts = <String, int>{};
    for (final form in forms) {
      final name = form.enemies.first.name;
      nameCounts[name] = (nameCounts[name] ?? 0) + 1;
    }
    final nameIndexes = <String, int>{};
    return [
      for (var index = 0; index < forms.length; index++)
        BattleQueryStage(
          id: index == 0 ? quest.questId : quest.questId * 100 + index,
          bossKey: forms[index].waveId,
          bossName: _dungeonFormName(
            forms[index].enemies.first.name,
            nameCounts,
            nameIndexes,
          ),
          label: difficulty.label,
          difficulty: 0,
          enemies: forms[index].enemies,
        ),
    ];
  }

  String _dungeonFormName(
    String name,
    Map<String, int> counts,
    Map<String, int> indexes,
  ) {
    if ((counts[name] ?? 0) <= 1) return name;
    final index = (indexes[name] ?? 0) + 1;
    indexes[name] = index;
    return '$name · 形态 $index';
  }

  ({String label, List<String> aliases}) _dungeonDifficulty(int index) {
    if (index == 0) {
      return (label: 'HARD', aliases: const ['hard', 'h', 'hrad']);
    }
    if (index == 1) {
      return (
        label: 'VERY HARD',
        aliases: const ['very hard', 'veryhard', 'vh'],
      );
    }
    final ex = index - 1;
    return (label: 'EX$ex', aliases: ['ex$ex', 'extreme$ex', 'extreme $ex']);
  }

  String _standardDifficulty(int difficulty) => switch (difficulty) {
    1 => 'NORMAL',
    2 => 'HARD',
    3 => 'VERY HARD',
    _ => 'EX${difficulty - 3}',
  };

  int _rowInt(Map<String, Object?> row, String key) =>
      (row[key] as num?)?.toInt() ?? 0;

  String _mirageAreaName(String questName) => questName.replaceFirst(
    RegExp(r'(?:第)?\d+[层層]$'),
    '',
  );

  String _battleDateRange(String startTime, String endTime) {
    String date(String value) => value.split(' ').first.replaceAll('-', '/');
    return '${date(startTime)} — ${date(endTime)}';
  }

  String? _abyssBossName(
    AbyssBossDataData boss,
    Map<int, AbyssWaveGroupDataData> waves,
    Map<int, AbyssEnemyParameterData> enemies,
  ) {
    final wave = waves[boss.waveGroupId];
    if (wave == null) return null;
    for (final enemyId in _abyssWaveEnemyIds(wave)) {
      final name = enemies[enemyId]?.name;
      if (name != null && name.isNotEmpty) return name;
    }
    return null;
  }

  BattleQueryEnemy _battleEnemy({
    required int enemyId,
    required int unitId,
    required String name,
    required int level,
    required int hp,
    required EnemyType type,
    List<int> weaknessTalentIds = const [],
  }) => BattleQueryEnemy(
    enemyId: enemyId,
    unitId: unitId,
    name: name,
    level: level,
    hp: hp,
    enemyType: type,
    weaknessTalentIds: weaknessTalentIds,
  );

  Future<Map<int, List<int>>> _battleWeaknesses(
    Set<int> enemyIds,
    Set<String> tables,
  ) async {
    if (enemyIds.isEmpty ||
        !tables.containsAll({'enemy_talent_weakness', 'talent_weakness'})) {
      return const {};
    }
    final rows =
        await (select(enemyTalentWeakness).join([
          innerJoin(
            talentWeakness,
            talentWeakness.resistId.equalsExp(enemyTalentWeakness.resistId),
          ),
        ])..where(enemyTalentWeakness.enemyId.isIn(enemyIds))).get();
    return {
      for (final row in rows)
        row.readTable(enemyTalentWeakness).enemyId: [
          if (row.readTable(talentWeakness).talent1 != 100) 1,
          if (row.readTable(talentWeakness).talent2 != 100) 2,
          if (row.readTable(talentWeakness).talent3 != 100) 3,
          if (row.readTable(talentWeakness).talent4 != 100) 4,
          if (row.readTable(talentWeakness).talent5 != 100) 5,
        ],
    };
  }

  Iterable<int> _waveEnemyIds(WaveGroupDataData wave) => [
    wave.enemyId1,
    wave.enemyId2,
    wave.enemyId3,
    wave.enemyId4,
    wave.enemyId5,
  ].where((id) => id != 0);

  Iterable<int> _abyssWaveEnemyIds(AbyssWaveGroupDataData wave) => [
    wave.enemyId1,
    wave.enemyId2,
    wave.enemyId3,
    wave.enemyId4,
    wave.enemyId5,
  ].where((id) => id != 0);

  List<BattleQueryEnemy> _uniqueBattleEnemies(
    Iterable<BattleQueryEnemy> enemies,
  ) => {
    for (final enemy in enemies) enemy.enemyId: enemy,
  }.values.toList(growable: false);

  Future<List<UnitSummary>> searchBondUnits(String search) async {
    final query = search.trim();
    final keyword = '%$query%';
    final idPrefix = '$query%';
    final rows =
        await (selectOnly(unitData, distinct: true)
              ..addColumns([unitData.unitId, unitData.unitName])
              ..join([
                innerJoin(
                  charaIdentity,
                  charaIdentity.unitId.equalsExp(unitData.unitId),
                ),
              ])
              ..where(unitData.searchAreaWidth.isBiggerThanValue(0))
              ..where(unitData.unitId.isSmallerThanValue(maxUnitId))
              ..where(
                query.isEmpty
                    ? const Constant(true)
                    : unitData.unitName.like(keyword) |
                          unitData.unitId.cast<String>().like(idPrefix),
              )
              ..orderBy([
                OrderingTerm.desc(unitData.startTime),
                OrderingTerm.desc(unitData.unitId),
              ])
              ..limit(80))
            .get();

    return rows
        .map(
          (row) => UnitSummary(
            unitId: row.read(unitData.unitId)!,
            unitName: row.read(unitData.unitName)!,
          ),
        )
        .toList(growable: false);
  }

  Future<List<CharacterBondStory>> getCharacterBondStories(int unitId) async {
    final charaId = unitId ~/ 100;
    final charaColumns = [
      charaStoryStatus.charaId1,
      charaStoryStatus.charaId2,
      charaStoryStatus.charaId3,
      charaStoryStatus.charaId4,
      charaStoryStatus.charaId5,
      charaStoryStatus.charaId6,
      charaStoryStatus.charaId7,
      charaStoryStatus.charaId8,
      charaStoryStatus.charaId9,
      charaStoryStatus.charaId10,
      charaStoryStatus.charaId11,
      charaStoryStatus.charaId12,
      charaStoryStatus.charaId13,
      charaStoryStatus.charaId14,
      charaStoryStatus.charaId15,
      charaStoryStatus.charaId16,
      charaStoryStatus.charaId17,
      charaStoryStatus.charaId18,
      charaStoryStatus.charaId19,
      charaStoryStatus.charaId20,
    ];
    final matchesCharacter = charaColumns
        .map((column) => column.equals(charaId))
        .reduce((left, right) => left | right);
    final rows =
        await (select(charaStoryStatus, distinct: true).join([
                leftOuterJoin(
                  storyDetail,
                  storyDetail.storyId.equalsExp(charaStoryStatus.storyId),
                ),
              ])
              ..where(matchesCharacter)
              ..orderBy([OrderingTerm.asc(charaStoryStatus.storyId)]))
            .get();

    return rows
        .map((row) {
          final status = row.readTable(charaStoryStatus);
          final detail = row.readTableOrNull(storyDetail);
          final bonuses = <CharacterBondBonus>[];
          final statusBonuses = [
            (type: status.statusType1, value: status.statusRate1),
            (type: status.statusType2, value: status.statusRate2),
            (type: status.statusType3, value: status.statusRate3),
            (type: status.statusType4, value: status.statusRate4),
            (type: status.statusType5, value: status.statusRate5),
          ];
          for (final bonus in statusBonuses) {
            final type = bonus.type;
            final value = bonus.value;
            if (type > 0 && value != 0) {
              bonuses.add(CharacterBondBonus(type: type, value: value));
            }
          }
          final detailTitle = detail?.title ?? '';
          return CharacterBondStory(
            storyId: status.storyId,
            title: detailTitle.isNotEmpty
                ? detailTitle
                : status.unlockStoryName,
            subTitle: detail?.subTitle ?? '',
            bonuses: bonuses,
          );
        })
        .toList(growable: false);
  }

  Future<UniqueEquipInfo?> getUniqueEquipInfo(
    int unitId, {
    int lv = 1,
    int slot = 1,
  }) async {
    final lvOffset = lv - 1.0;
    final lvVar = Variable.withReal(lvOffset);

    // 别名简化
    final a = uniqueEquipmentData; // unique_equipment_data
    final b = uniqueEquipEnhanceRate; // unique_equip_enhance_rate
    final uu = unitUniqueEquipment; // unit_unique_equipment

    // 当前拥有关系只使用 unit_unique_equipment；旧表仅保留兼容模型。
    final query = selectOnly(a, distinct: true)
      ..join([
        leftOuterJoin(b, b.equipmentId.equalsExp(a.equipmentId)),
        leftOuterJoin(uu, uu.equipId.equalsExp(a.equipmentId)),
      ])
      ..where(uu.unitId.equals(unitId))
      ..where(
        // b.min_lv <= 2
        b.minLv.isSmallerOrEqualValue(2),
      )
      ..where(
        CustomExpression<int>(
          '${a.tableName}.${a.equipmentId.name} % 10',
        ).equals(slot),
      );

    query.addColumns([uu.unitId]);

    // 基本信息
    query.addColumns([a.equipmentId, a.equipmentName, a.description]);

    // 定义一个小工具：c = base + rate * lvOffset
    Expression<double> scaled(RealColumn base, RealColumn rate) =>
        base + rate * lvVar;

    final hp = scaled(a.hp, b.hp);
    final atk = scaled(a.atk, b.atk);
    final magicStr = scaled(a.magicStr, b.magicStr);
    final def = scaled(a.def_, b.def_);
    final magicDef = scaled(a.magicDef, b.magicDef);
    final physicalCritical = scaled(a.physicalCritical, b.physicalCritical);
    final magicCritical = scaled(a.magicCritical, b.magicCritical);
    final waveHpRecovery = scaled(a.waveHpRecovery, b.waveHpRecovery);
    final waveEnergyRecovery = scaled(
      a.waveEnergyRecovery,
      b.waveEnergyRecovery,
    );
    final dodge = scaled(a.dodge, b.dodge);
    final physicalPenetrate = scaled(a.physicalPenetrate, b.physicalPenetrate);
    final magicPenetrate = scaled(a.magicPenetrate, b.magicPenetrate);
    final lifeSteal = scaled(a.lifeSteal, b.lifeSteal);
    final hpRecoveryRate = scaled(a.hpRecoveryRate, b.hpRecoveryRate);
    final energyRecoveryRate = scaled(
      a.energyRecoveryRate,
      b.energyRecoveryRate,
    );
    final energyReduceRate = scaled(a.energyReduceRate, b.energyReduceRate);
    final accuracy = scaled(a.accuracy, b.accuracy);

    // 加入这些表达式列
    query.addColumns([
      hp,
      atk,
      magicStr,
      def,
      magicDef,
      physicalCritical,
      magicCritical,
      waveHpRecovery,
      waveEnergyRecovery,
      dodge,
      physicalPenetrate,
      magicPenetrate,
      lifeSteal,
      hpRecoveryRate,
      energyRecoveryRate,
      energyReduceRate,
      accuracy,
    ]);

    // 读取一行
    final row = await query.getSingleOrNull();
    if (row == null) return null;

    final unitIdFromUu = row.read(uu.unitId);

    return UniqueEquipInfo(
      unitId: unitIdFromUu ?? unitId,
      equipmentId: row.read(a.equipmentId) ?? 0,
      equipmentName: row.read(a.equipmentName) ?? '',
      description: row.read(a.description) ?? '',
      hp: row.read(hp) ?? 0,
      atk: row.read(atk) ?? 0,
      magicStr: row.read(magicStr) ?? 0,
      def_: row.read(def) ?? 0,
      magicDef: row.read(magicDef) ?? 0,
      physicalCritical: row.read(physicalCritical) ?? 0,
      magicCritical: row.read(magicCritical) ?? 0,
      waveHpRecovery: row.read(waveHpRecovery) ?? 0,
      waveEnergyRecovery: row.read(waveEnergyRecovery) ?? 0,
      dodge: row.read(dodge) ?? 0,
      physicalPenetrate: row.read(physicalPenetrate) ?? 0,
      magicPenetrate: row.read(magicPenetrate) ?? 0,
      lifeSteal: row.read(lifeSteal) ?? 0,
      hpRecoveryRate: row.read(hpRecoveryRate) ?? 0,
      energyRecoveryRate: row.read(energyRecoveryRate) ?? 0,
      energyReduceRate: row.read(energyReduceRate) ?? 0,
      accuracy: row.read(accuracy) ?? 0,
      isTpLimitAction: 0, // 原 SQL 常量 0
    );
  }

  Future<UnitEnemyDataData?> getEnemyData(int unitId) async {
    return (select(
      unitEnemyData,
    )..where((t) => t.unitId.equals(unitId))).map((e) => e).getSingleOrNull();
  }

  Future<EnemyWeaknessInfo?> getEnemyTalentWeakness(int enemyId) async {
    final row =
        select(talentWeakness).join([
            leftOuterJoin(
              enemyTalentWeakness,
              enemyTalentWeakness.resistId.equalsExp(talentWeakness.resistId),
            ),
          ])
          ..addColumns([enemyTalentWeakness.enemyId])
          ..where(enemyTalentWeakness.enemyId.equals(enemyId))
          ..limit(1);
    final result = await row.getSingleOrNull();
    if (result == null) return null;
    final tw = result.readTable(talentWeakness);
    return EnemyWeaknessInfo(
      enemyId: result.read(enemyTalentWeakness.enemyId) ?? enemyId,
      resistId: tw.resistId,
      talent1: tw.talent1,
      talent2: tw.talent2,
      talent3: tw.talent3,
      talent4: tw.talent4,
      talent5: tw.talent5,
    );
  }

  Future<EnemyParameterData?> getEnemyParameters(int enemyId) async {
    return (select(
      enemyParameter,
    )..where((t) => t.enemyId.equals(enemyId))).getSingleOrNull();
  }

  Future<EnemyParameterData?> getEnemyParameter(int enemyId) async {
    return (select(
      enemyParameter,
    )..where((t) => t.enemyId.equals(enemyId))).map((e) => e).getSingleOrNull();
  }

  Future<EventEnemyParameterData?> getEventEnemyParameter(int enemyId) async {
    return (select(
      eventEnemyParameter,
    )..where((t) => t.enemyId.equals(enemyId))).map((e) => e).getSingleOrNull();
  }

  Future<TalentQuestEnemyParameterData?> getTalentQuestEnemyParameter(
    int enemyId,
  ) async {
    return (select(
      talentQuestEnemyParameter,
    )..where((t) => t.enemyId.equals(enemyId))).map((e) => e).getSingleOrNull();
  }

  Future<ShioriEnemyParameterData?> getShioriEnemyParameter(int enemyId) async {
    return (select(
      shioriEnemyParameter,
    )..where((t) => t.enemyId.equals(enemyId))).map((e) => e).getSingleOrNull();
  }

  Future<SreEnemyParameterData?> getSreEnemyParameter(int enemyId) async {
    return (select(
      sreEnemyParameter,
    )..where((t) => t.enemyId.equals(enemyId))).map((e) => e).getSingleOrNull();
  }

  Future<TowerEnemyParameterData?> getTowerEnemyParameter(int enemyId) async {
    return (select(
      towerEnemyParameter,
    )..where((t) => t.enemyId.equals(enemyId))).map((e) => e).getSingleOrNull();
  }

  Future<SevenEnemyParameterData?> getSevenEnemyParameter(int enemyId) async {
    return (select(
      sevenEnemyParameter,
    )..where((t) => t.enemyId.equals(enemyId))).map((e) => e).getSingleOrNull();
  }

  Future<Map<String, Object?>?> getSekaiEnemyParameter(int enemyId) async {
    if (!(await _databaseTables()).contains('sekai_enemy_parameter')) {
      return null;
    }
    final row = await customSelect(
      'SELECT * FROM sekai_enemy_parameter WHERE sekai_enemy_id = ?',
      variables: [Variable<int>(enemyId)],
    ).getSingleOrNull();
    return row?.data;
  }

  Future<AbyssEnemyParameterData?> getAbyssEnemyParameter(int enemyId) async {
    if (!(await _databaseTables()).contains('abyss_enemy_parameter')) {
      return null;
    }
    return (select(
      abyssEnemyParameter,
    )..where((row) => row.enemyId.equals(enemyId))).getSingleOrNull();
  }

  Future<Map<String, Object?>?> getMirageEnemyParameter(int enemyId) async {
    if (!(await _databaseTables()).contains('mirage_enemy_parameter')) {
      return null;
    }
    final row = await customSelect(
      'SELECT * FROM mirage_enemy_parameter WHERE enemy_id = ?',
      variables: [Variable<int>(enemyId)],
    ).getSingleOrNull();
    return row?.data;
  }

  /// Searches every enemy-parameter source available in the downloaded DB.
  /// Missing regional tables and columns are handled at runtime so a database
  /// from one server does not prevent the remaining sources from being used.
  Future<List<EnemySearchResult>> searchEnemyParameters({
    required String search,
    EnemyType type = EnemyType.all,
    bool searchById = false,
    bool ascending = false,
  }) async {
    final query = search.trim();
    if (query.isEmpty || type == EnemyType.clan) return const [];

    final databaseTables = await _databaseTables();
    final sources = type == EnemyType.all
        ? enemyParameterTables.entries
        : enemyParameterTables.entries.where((entry) => entry.key == type);
    final selects = <String>[];
    final variables = <Variable<Object>>[];

    for (final source in sources) {
      final definition = source.value;
      if (!databaseTables.contains(definition.tableName)) continue;
      final columns = await _tableColumns(definition.tableName);
      if (!columns.contains(definition.idColumn) ||
          !columns.contains('unit_id')) {
        continue;
      }

      final parameterName = columns.contains('name')
          ? "NULLIF(p.name, '')"
          : 'NULL';
      final nameExpression =
          "COALESCE($parameterName, NULLIF(u.unit_name, ''), '')";
      final levelExpression = columns.contains('level') ? 'p.level' : '0';
      final hpExpression = columns.contains('hp') ? 'p.hp' : '0';
      final whereExpression = searchById
          ? '''
            instr(CAST(p.${definition.idColumn} AS TEXT), ?) > 0
            OR instr(CAST(p.unit_id AS TEXT), ?) > 0
          '''
          : '''
            instr(lower($nameExpression), lower(?)) > 0
            OR instr(CAST(p.${definition.idColumn} AS TEXT), ?) > 0
            OR instr(CAST(p.unit_id AS TEXT), ?) > 0
          ''';

      selects.add('''
        SELECT
          p.${definition.idColumn} AS enemy_id,
          p.unit_id AS unit_id,
          $nameExpression AS name,
          $levelExpression AS level,
          $hpExpression AS hp,
          '${source.key.name}' AS source_type
        FROM ${definition.tableName} AS p
        LEFT JOIN unit_enemy_data AS u ON u.unit_id = p.unit_id
        WHERE $whereExpression
      ''');
      variables.add(Variable<String>(query));
      variables.add(Variable<String>(query));
      if (!searchById) variables.add(Variable<String>(query));
    }

    if (selects.isEmpty) return const [];
    final direction = ascending ? 'ASC' : 'DESC';
    final rows = await customSelect('''
      SELECT * FROM (${selects.join(' UNION ALL ')})
      ORDER BY enemy_id $direction, source_type ASC
      ''', variables: variables).get();

    return rows
        .map(
          (row) => EnemySearchResult(
            enemyId: row.read<int>('enemy_id'),
            unitId: row.read<int>('unit_id'),
            name: row.read<String>('name'),
            level: row.read<int>('level'),
            hp: row.read<int>('hp'),
            type: EnemyType.values.byName(row.read<String>('source_type')),
          ),
        )
        .toList(growable: false);
  }

  Future<EnemyMPart?> getEnemyMParts(int enemyId) async {
    return (select(
      enemyMParts,
    )..where((t) => t.enemyId.equals(enemyId))).map((e) => e).getSingleOrNull();
  }

  Future<List<ClanBattleData>> getClanBattles({
    int? clanBattleId,
    int limit = 12,
  }) async {
    final minPhase = clanBattle2MapData.phase.min();
    final maxPhase = clanBattle2MapData.phase.max();
    final query = selectOnly(clanBattle2MapData)
      ..addColumns([
        clanBattle2MapData.clanBattleId,
        clanBattleSchedule.releaseMonth,
        clanBattleSchedule.startTime,
        clanBattleSchedule.endTime,
        minPhase,
        maxPhase,
      ])
      ..join([
        innerJoin(
          clanBattleSchedule,
          clanBattleSchedule.clanBattleId.equalsExp(
            clanBattle2MapData.clanBattleId,
          ),
        ),
      ])
      ..where(
        clanBattle2MapData.lapNumFrom.isBiggerThanValue(1) |
            clanBattle2MapData.clanBattleId.isSmallerThanValue(1011),
      )
      ..groupBy([clanBattle2MapData.clanBattleId])
      ..orderBy([
        OrderingTerm.desc(clanBattle2MapData.clanBattleId),
        OrderingTerm.asc(clanBattle2MapData.lapNumFrom),
      ])
      ..limit(limit);
    if (clanBattleId != null) {
      query.where(clanBattle2MapData.clanBattleId.equals(clanBattleId));
    }
    final rows = await query.get();

    return rows
        .map(
          (row) => ClanBattleData(
            clanBattleId: row.read(clanBattle2MapData.clanBattleId)!,
            releaseMonth: row.read(clanBattleSchedule.releaseMonth)!,
            startTime: row.read(clanBattleSchedule.startTime)!,
            endTime: row.read(clanBattleSchedule.endTime),
            minPhase: row.read(minPhase)!,
            maxPhase: row.read(maxPhase)!,
          ),
        )
        .toList(growable: false);
  }

  Future<List<ClanBattlePhaseData>> getClanBattlePhases(
    int clanBattleId,
  ) async {
    final normalizedLapFrom =
        CaseWhenExpression(
              cases: [
                CaseWhen(
                  clanBattle2MapData.lapNumFrom.isBiggerOrEqualValue(1),
                  then: clanBattle2MapData.lapNumFrom,
                ),
              ],
              orElse: const Constant(1),
            )
            as Expression<int>;
    final minLapFrom = normalizedLapFrom.min();
    final minLapTo = clanBattle2MapData.lapNumTo.min();
    final maxLapTo = clanBattle2MapData.lapNumTo.max();
    final waveExpressions = [
      clanBattle2MapData.waveGroupId1.min(),
      clanBattle2MapData.waveGroupId2.min(),
      clanBattle2MapData.waveGroupId3.min(),
      clanBattle2MapData.waveGroupId4.min(),
      clanBattle2MapData.waveGroupId5.min(),
    ];
    final phaseRows =
        await (selectOnly(clanBattle2MapData)
              ..addColumns([
                clanBattle2MapData.phase,
                minLapFrom,
                minLapTo,
                maxLapTo,
                ...waveExpressions,
              ])
              ..where(clanBattle2MapData.clanBattleId.equals(clanBattleId))
              ..where(
                clanBattle2MapData.lapNumFrom.isBiggerOrEqualValue(1) |
                    clanBattle2MapData.clanBattleId.isSmallerThanValue(1011),
              )
              ..groupBy([clanBattle2MapData.phase])
              ..orderBy([OrderingTerm.asc(clanBattle2MapData.phase)]))
            .get();

    final phaseMaps = [
      for (final row in phaseRows)
        (
          phase: row.read(clanBattle2MapData.phase)!,
          lapFrom: row.read(minLapFrom) ?? 1,
          lapTo: row.read(minLapTo) == -1 ? -1 : (row.read(maxLapTo) ?? -1),
          waveIds: [
            for (final expression in waveExpressions) ?row.read(expression),
          ],
        ),
    ];
    final waveIds = phaseMaps
        .expand((phase) => phase.waveIds)
        .toSet()
        .toList(growable: false);
    if (waveIds.isEmpty) return const [];

    final bossRows = await (select(waveGroupData).join([
      innerJoin(
        enemyParameter,
        enemyParameter.enemyId.equalsExp(waveGroupData.enemyId1),
      ),
      leftOuterJoin(
        enemyTalentWeakness,
        enemyTalentWeakness.enemyId.equalsExp(enemyParameter.enemyId),
      ),
      leftOuterJoin(
        talentWeakness,
        talentWeakness.resistId.equalsExp(enemyTalentWeakness.resistId),
      ),
    ])..where(waveGroupData.waveGroupId.isIn(waveIds))).get();
    final bossByWaveId = <int, ClanBattleBossData>{};
    for (final row in bossRows) {
      final wave = row.readTable(waveGroupData);
      final enemy = row.readTable(enemyParameter);
      bossByWaveId.putIfAbsent(
        wave.waveGroupId,
        () => ClanBattleBossData(
          index: 0,
          enemyId: enemy.enemyId,
          unitId: enemy.unitId,
          name: enemy.name,
          hp: enemy.hp,
          weaknessTalentIds: [
            if ((row.read(talentWeakness.talent1) ?? 100) != 100) 1,
            if ((row.read(talentWeakness.talent2) ?? 100) != 100) 2,
            if ((row.read(talentWeakness.talent3) ?? 100) != 100) 3,
            if ((row.read(talentWeakness.talent4) ?? 100) != 100) 4,
            if ((row.read(talentWeakness.talent5) ?? 100) != 100) 5,
          ],
        ),
      );
    }

    return [
      for (final phase in phaseMaps)
        if (phase.waveIds.any(bossByWaveId.containsKey))
          ClanBattlePhaseData(
            phase: phase.phase,
            lapFrom: phase.lapFrom,
            lapTo: phase.lapTo,
            bosses: [
              for (var index = 0; index < phase.waveIds.length; index++)
                if (bossByWaveId[phase.waveIds[index]] case final boss?)
                  ClanBattleBossData(
                    index: index + 1,
                    enemyId: boss.enemyId,
                    unitId: boss.unitId,
                    name: boss.name,
                    hp: boss.hp,
                    weaknessTalentIds: boss.weaknessTalentIds,
                  ),
            ],
          ),
    ];
  }
}
