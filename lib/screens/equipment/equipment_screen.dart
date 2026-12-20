import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';

import '../../data/inventory_store.dart';
import '../../models/equipment.dart';
import '../../theme/app_colors.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/status_chip.dart';
import 'equipment_detail_screen.dart';

class EquipmentScreen extends StatefulWidget {
  const EquipmentScreen({super.key});

  @override
  State<EquipmentScreen> createState() => _EquipmentScreenState();
}

class _EquipmentScreenState extends State<EquipmentScreen> {
  int _tab = 0;
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<InventoryStore>();
    final byPriority = store.byPriority;
    if (_searchController.text != store.searchQuery) {
      _searchController.value = TextEditingValue(
        text: store.searchQuery,
        selection: TextSelection.collapsed(offset: store.searchQuery.length),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Оборудование',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                              ),
                        ),
                      ),
                      Text(
                        '${store.filteredItems.length} / ${store.totalCount}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _searchController,
                    onChanged: store.setSearchQuery,
                    decoration: InputDecoration(
                      hintText: 'Название, инв. номер или штрихкод',
                      prefixIcon: const Icon(
                        PhosphorIconsBold.magnifyingGlass,
                        size: 18,
                        color: AppColors.textMuted,
                      ),
                      suffixIcon: store.searchQuery.isEmpty
                          ? null
                          : IconButton(
                              onPressed: () {
                                _searchController.clear();
                                store.setSearchQuery('');
                              },
                              icon: const Icon(
                                PhosphorIconsBold.x,
                                size: 16,
                                color: AppColors.textMuted,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 36,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _FilterChip(
                          label: 'Все',
                          selected: store.statusFilter == null,
                          onTap: () => store.setStatusFilter(null),
                        ),
                        ...EquipmentStatus.values.map(
                          (status) => Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: _FilterChip(
                              label: status.label,
                              color: status.color,
                              selected: store.statusFilter == status,
                              onTap: () => store.setStatusFilter(
                                store.statusFilter == status ? null : status,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _Tabs(
                    selected: _tab,
                    onChanged: (value) => setState(() => _tab = value),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                physics: const BouncingScrollPhysics(),
                children: [
                  if (_tab == 0) ...[
                    if (store.filteredItems.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: EmptyState(
                          title: 'Ничего не найдено',
                          subtitle:
                              'Измените фильтр или добавьте оборудование кнопкой «Добавить».',
                        ),
                      )
                    else ...[
                      _PrioritySection(
                        title: 'Высокий приоритет',
                        color: AppColors.red,
                        items: byPriority[EquipmentPriority.high] ?? [],
                      ),
                      _PrioritySection(
                        title: 'Средний приоритет',
                        color: AppColors.orange,
                        items: byPriority[EquipmentPriority.medium] ?? [],
                      ),
                      _PrioritySection(
                        title: 'Низкий приоритет',
                        color: AppColors.blue,
                        items: byPriority[EquipmentPriority.low] ?? [],
                      ),
                    ],
                  ] else if (_tab == 1) ...[
                    ...() {
                      final plan = store.filteredItems
                          .where(
                            (e) =>
                                e.nextMaintenance != null &&
                                e.nextMaintenance!.isAfter(
                                  DateTime.now().subtract(
                                    const Duration(days: 1),
                                  ),
                                ),
                          )
                          .toList()
                        ..sort(
                          (a, b) => a.nextMaintenance!
                              .compareTo(b.nextMaintenance!),
                        );
                      if (plan.isEmpty) {
                        return [
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 40),
                            child: EmptyState(
                              icon: PhosphorIconsBold.calendarBlank,
                              title: 'План обслуживания пуст',
                              subtitle:
                                  'У оборудования пока нет ближайших дат ТО.',
                            ),
                          ),
                        ];
                      }
                      return plan.map((e) => _EquipmentTile(item: e)).toList();
                    }(),
                  ] else ...[
                    ...() {
                      final done = store.filteredItems
                          .where(
                            (e) =>
                                e.status == EquipmentStatus.active ||
                                e.status == EquipmentStatus.decommissioned,
                          )
                          .toList();
                      if (done.isEmpty) {
                        return [
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 40),
                            child: EmptyState(
                              title: 'Нет единиц в этом разделе',
                              subtitle:
                                  'Здесь отображаются активные и списанные позиции.',
                            ),
                          ),
                        ];
                      }
                      return done.map((e) => _EquipmentTile(item: e)).toList();
                    }(),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.color,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final accent = color ?? AppColors.neon;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? accent.withValues(alpha: 0.2) : AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? accent : AppColors.cardBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? accent : AppColors.textSecondary,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.selected, required this.onChanged});

  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    const labels = ['Сегодня', 'План', 'Готово'];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: List.generate(labels.length, (index) {
          final isSelected = selected == index;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.neon : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  labels[index],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isSelected ? Colors.black : AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _PrioritySection extends StatelessWidget {
  const _PrioritySection({
    required this.title,
    required this.color,
    required this.items,
  });

  final String title;
  final Color color;
  final List<Equipment> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 10),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        ...items.map((item) => _EquipmentTile(item: item)),
      ],
    );
  }
}

class _EquipmentTile extends StatelessWidget {
  const _EquipmentTile({required this.item});

  final Equipment item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        padding: const EdgeInsets.all(14),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => EquipmentDetailScreen(equipmentId: item.id),
            ),
          );
        },
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Text(item.imageEmoji, style: const TextStyle(fontSize: 20)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${item.inventoryNumber} · ${item.barcode}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${item.category} · ${item.responsible}',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                StatusChip(
                  label: item.status.label,
                  color: item.status.color,
                  compact: true,
                ),
                const SizedBox(height: 6),
                Text(
                  item.location.split('·').first.trim(),
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
