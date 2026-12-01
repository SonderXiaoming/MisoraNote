import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:misora_note/constants.dart';
import 'package:misora_note/core/db/model.dart';
import 'package:misora_note/core/di/di.dart';
import 'package:misora_note/features/component/custom_icon.dart';
import 'package:misora_note/features/component/base.dart';
import 'package:misora_note/features/component/card/unit_card.dart';
import 'package:misora_note/l10n/app_localizations.dart';

import 'package:misora_note/features/component/drop_drown.dart';

class SearchFilters extends StatelessWidget {
  final UnitSearchData searchData;
  final bool hasUnitRoles;
  final bool hasUnique1SpUnits;
  final VoidCallback onChanged;

  const SearchFilters({
    super.key,
    required this.searchData,
    required this.hasUnitRoles,
    required this.hasUnique1SpUnits,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final textStyle = Theme.of(context).textTheme.bodyMedium;
    final equipment = (
      searchData.hasUnique1,
      searchData.hasUnique2,
      searchData.hasUnique1Sp,
    );
    final filters = [
      DropdownWithRadio<(Talent?,)>(
        label: t.talent,
        value: (searchData.talent,),
        items: [
          ((null,), t.talent),
          ...Talent.values.map((type) => ((type,), type.getName(t))),
        ],
        itemStyleBuilder: (item) =>
            textStyle?.copyWith(color: _filterColor(item?.$1?.color)),
        onChanged: (value) {
          if (searchData.talent == value?.$1) return;
          searchData.talent = value?.$1;
          onChanged();
        },
      ),
      DropdownWithRadio<(SearchAreaWidthType?,)>(
        label: t.position,
        value: (searchData.searchAreaWidth,),
        items: [
          ((null,), t.position),
          ...SearchAreaWidthType.values.map(
            (type) => ((type,), type.getName(t)),
          ),
        ],
        itemStyleBuilder: (item) =>
            textStyle?.copyWith(color: _filterColor(item?.$1?.color)),
        onChanged: (value) {
          if (searchData.searchAreaWidth == value?.$1) return;
          searchData.searchAreaWidth = value?.$1;
          onChanged();
        },
      ),
      DropdownWithRadio<(AtkType?,)>(
        label: t.attack_type,
        value: (searchData.atkType,),
        items: [
          ((null,), t.attack_type),
          ...AtkType.values.map((type) => ((type,), type.getName(t))),
        ],
        itemStyleBuilder: (item) =>
            textStyle?.copyWith(color: _filterColor(item?.$1?.color)),
        onChanged: (value) {
          if (searchData.atkType == value?.$1) return;
          searchData.atkType = value?.$1;
          onChanged();
        },
      ),
      DropdownWithRadio<(bool?, bool?, bool)>(
        label: t.tool_unique_equip,
        value: equipment,
        items: [
          ((null, null, false), t.tool_unique_equip),
          ((true, null, false), '${t.tool_unique_equip}1'),
          if (hasUnique1SpUnits) ((true, null, true), t.unique_equip_sp_filter),
          ((true, true, false), '${t.tool_unique_equip}2'),
        ],
        onChanged: (value) {
          if (value == null || value == equipment) return;
          searchData.hasUnique1 = value.$1;
          searchData.hasUnique2 = value.$2;
          searchData.hasUnique1Sp = value.$3;
          onChanged();
        },
      ),
      if (hasUnitRoles)
        DropdownWithRadio<(UnitRoleType?,)>(
          label: t.unit_role_filter,
          value: (searchData.role,),
          items: [
            ((null,), t.unit_role_filter),
            ...UnitRoleType.values.map((type) => ((type,), type.getName(t))),
          ],
          itemStyleBuilder: (item) =>
              textStyle?.copyWith(color: _filterColor(item?.$1?.color)),
          onChanged: (value) {
            if (searchData.role == value?.$1) return;
            searchData.role = value?.$1;
            onChanged();
          },
        ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 8.0;
        final columns = (constraints.maxWidth ~/ 104).clamp(1, filters.length);
        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final filter in filters) SizedBox(width: width, child: filter),
          ],
        );
      },
    );
  }

  Color? _filterColor(int? color) => color == null ? null : Color(color);
}

class ShowResult extends StatefulWidget {
  final List<int> unitIds;
  final Map<int, bool> r6Units;
  final bool isSearching;
  final String searchQuery;

  const ShowResult({
    super.key,
    required this.unitIds,
    required this.r6Units,
    this.isSearching = false,
    this.searchQuery = '',
  });

  @override
  State<ShowResult> createState() => _ShowResult();
}

class _ShowResult extends State<ShowResult> {
  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final texttheme = theme.textTheme;
    // 如果正在搜索，显示加载状态
    if (widget.isSearching) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              widget.searchQuery.isEmpty
                  ? t.searching
                  : '${t.searching}: "${widget.searchQuery}"',
              style: texttheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    // 如果没有结果，显示相应提示
    if (widget.unitIds.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, size: 64, color: theme.colorScheme.outline),
            const SizedBox(height: 16),
            Text(
              t.no_search_result,
              style: texttheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    final mediaWidth = MediaQuery.of(context).size.width;
    const padding = 16.0;
    // 计算每行显示多少列
    int crossAxisCount;
    double cardWidth;

    if (mediaWidth > 1200) {
      crossAxisCount = 3;
      cardWidth = (mediaWidth - padding * 4) / 3; // 减去padding
    } else if (mediaWidth > 800) {
      crossAxisCount = 2;
      cardWidth = (mediaWidth - padding * 3) / 2;
    } else {
      crossAxisCount = 1;
      cardWidth = mediaWidth - padding * 2;
    }

    return CustomScrollView(
      cacheExtent: MediaQuery.of(context).size.height,
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(padding),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              childAspectRatio: 1408 / 792,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            delegate: SliverChildBuilderDelegate((context, index) {
              final unitId = widget.unitIds[index];
              return Hero(
                tag: "unit_card_$unitId",
                child: UnitCard(
                  unitId: unitId,
                  isR6: widget.r6Units[unitId] ?? false,
                  size: (cardWidth, cardWidth * 792 / 1408),
                ),
              );
            }, childCount: widget.unitIds.length),
          ),
        ),
      ],
    );
  }
}

class UnitSearch extends ConsumerStatefulWidget {
  final List<int> perUnitIds;
  const UnitSearch({super.key, required this.perUnitIds});

  @override
  ConsumerState<UnitSearch> createState() => _UnitSearchState();
}

class _UnitSearchState extends ConsumerState<UnitSearch> {
  final SearchController searchController = SearchController();
  final FocusNode searchFocusNode = FocusNode();
  late List<int> results;
  String searchQuery = '';
  bool isSearching = false; // 是否正在搜索
  bool isSearchById = false; // 是否按ID搜索
  bool isAscending = false; // 是否正序排列
  UnitRankType rankType = UnitRankType.lastUpdate; // 排序方式
  final searchData = UnitSearchData();
  int _searchRequest = 0;

  @override
  void initState() {
    super.initState();
    results = widget.perUnitIds;
    performSearchWithFilters(showLoading: results.isEmpty);
  }

  @override
  void dispose() {
    searchController.dispose();
    searchFocusNode.dispose();
    super.dispose();
  }

  void onSearchChanged(String query) {
    searchQuery = query.trim();
    searchData.unitId = isSearchById ? int.tryParse(searchQuery) : null;
    searchData.unitName = !isSearchById && searchQuery.isNotEmpty
        ? searchQuery
        : null;
    performSearchWithFilters();
  }

  void toggleSearchMode() {
    isSearchById = !isSearchById;
    searchController.clear();
    onSearchChanged('');
    searchFocusNode.requestFocus();
  }

  void toggleSortOrder() {
    isAscending = !isAscending;
    performSearchWithFilters();
  }

  void changeRankType(UnitRankType? newRankType) {
    if (newRankType != null && newRankType != rankType) {
      rankType = newRankType;
      performSearchWithFilters();
    }
  }

  void clearSearch() {
    searchController.clear();
    searchQuery = '';
    searchData.clear();
    performSearchWithFilters();
    searchFocusNode.requestFocus();
  }

  Future<void> performSearchWithFilters({bool showLoading = true}) async {
    final request = ++_searchRequest;
    final unitId = searchData.unitId;
    if (isSearchById &&
        searchQuery.isNotEmpty &&
        (unitId == null || unitId <= 0)) {
      setState(() {
        results = [];
        isSearching = false;
      });
      return;
    }
    setState(() {
      isSearching = showLoading;
    });
    final db = ref.read(dbProvider);
    List<int> unitIds;
    try {
      final units = await db.getUnitsData(
        type: rankType,
        searchData: searchData,
        isDesc: !isAscending,
      );
      unitIds = units.map((unit) => unit.unitId).toList();
    } catch (_) {
      unitIds = [];
    }
    if (!mounted || request != _searchRequest) return;
    setState(() {
      results = unitIds;
      isSearching = false;
    });
  }

  void clearFilters() {
    searchData.clearFilters();
    performSearchWithFilters();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final db = ref.watch(dbProvider);
    final r6Units = <int, bool>{};
    for (var id in db.r6Units) {
      r6Units[id] = true;
    }
    final texttheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: Column(
        children: [
          // 自定义顶部栏：返回键 + 搜索框
          Container(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 8,
              left: 16,
              right: 16,
              bottom: 8,
            ),
            color: colors.surface,
            child: Row(
              children: [
                // 返回按钮
                const CustomIconButton(backgroundSize: 40, paddingValue: 0),
                const SizedBox(width: 12),

                // 搜索框
                Expanded(
                  child: SearchBar(
                    controller: searchController,
                    hintText: isSearchById
                        ? t.search_hit_id
                        : t.search_hit_name,
                    onChanged: onSearchChanged,
                    textInputAction: TextInputAction.search,
                    keyboardType: isSearchById
                        ? TextInputType.number
                        : TextInputType.text,
                    leading: Icon(Icons.search, color: colors.primary),
                    trailing: searchQuery.isNotEmpty || searchData.hasFilters
                        ? [
                            if (searchData.hasFilters)
                              IconButton(
                                icon: Icon(
                                  Icons.filter_list_off,
                                  color: Color(CustomColors.colorOrange),
                                  size: 20,
                                ),
                                onPressed: clearFilters,
                              ),
                            if (searchQuery.isNotEmpty)
                              IconButton(
                                icon: Icon(
                                  Icons.clear,
                                  color: colors.onSurfaceVariant,
                                ),
                                onPressed: clearSearch,
                              ),
                          ]
                        : <Widget>[],
                    backgroundColor: WidgetStateProperty.all(
                      colors.surfaceContainerLowest,
                    ),
                    shadowColor: WidgetStateProperty.all(Colors.transparent),
                    surfaceTintColor: WidgetStateProperty.all(
                      Colors.transparent,
                    ),
                    side: WidgetStateProperty.resolveWith((states) {
                      if (states.contains(WidgetState.focused)) {
                        return BorderSide(color: colors.primary, width: 2);
                      }
                      return BorderSide(color: colors.outlineVariant);
                    }),
                    shape: WidgetStateProperty.all(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    padding: WidgetStateProperty.all(
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                CustomIconButton(
                  backgroundColor: Colors.transparent,
                  onTap: toggleSearchMode,
                  child: Icon(
                    isSearchById ? Icons.tag : Icons.person,
                    color: colors.primary,
                    size: 25,
                  ),
                ),
                const SizedBox(width: 4),
                PopupMenuButton<UnitRankType>(
                  onSelected: changeRankType,
                  position: PopupMenuPosition.under,
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  color: colors.surfaceContainerHigh,
                  constraints: BoxConstraints(
                    minWidth: 120,
                    maxWidth: 150,
                    maxHeight: 300,
                  ),
                  itemBuilder: (BuildContext context) {
                    return UnitRankType.values.map((UnitRankType type) {
                      final isSelected = type == rankType;
                      return PopupMenuItem<UnitRankType>(
                        value: type,
                        child: Row(
                          children: [
                            Icon(
                              isSelected
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_unchecked,
                              size: 16,
                              color: isSelected
                                  ? colors.primary
                                  : colors.outline,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                type.getName(t),
                                style: texttheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList();
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    child: Icon(Icons.sort, color: colors.primary, size: 22),
                  ),
                ),
                const SizedBox(width: 4),
                CustomIconButton(
                  backgroundColor: Colors.transparent,
                  onTap: toggleSortOrder,
                  child: Icon(
                    isAscending ? Icons.arrow_upward : Icons.arrow_downward,
                    color: colors.primary,
                    size: 25,
                  ),
                ),
              ],
            ),
          ),
          // 搜索过滤器
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: colors.surface,
            child: SearchFilters(
              searchData: searchData,
              hasUnitRoles: db.hasUnitRoles,
              hasUnique1SpUnits: db.hasUnique1SpUnits,
              onChanged: performSearchWithFilters,
            ),
          ),
          // 搜索结果区域
          Expanded(
            child: ShowResult(
              unitIds: results,
              r6Units: r6Units,
              isSearching: isSearching,
              searchQuery: searchQuery,
            ),
          ),
        ],
      ),
    );
  }
}
