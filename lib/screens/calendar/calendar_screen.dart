import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';

import '../../data/inventory_store.dart';
import '../../data/mock_data.dart';
import '../../models/equipment.dart';
import '../../theme/app_colors.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/section_header.dart';
import '../equipment/equipment_detail_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, this.embedded = false});

  /// Если true — без собственного Scaffold (вкладка «Операции»).
  final bool embedded;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _focusedMonth;
  late DateTime _selectedDay;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _focusedMonth = DateTime(now.year, now.month);
    _selectedDay = DateTime(now.year, now.month, now.day);
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  List<MaintenanceEvent> _buildEvents(InventoryStore store) {
    final events = <MaintenanceEvent>[...MockData.maintenanceEvents];
    for (final item in store.items) {
      final date = item.nextMaintenance;
      if (date == null) continue;
      events.add(
        MaintenanceEvent(
          id: 'eq-${item.id}',
          title: 'Плановое ТО',
          equipmentName: item.name,
          date: DateTime(date.year, date.month, date.day),
          timeLabel: 'по графику',
          type: 'ТО',
          color: item.priority.color,
          equipmentId: item.id,
        ),
      );
    }
    return events;
  }

  List<MaintenanceEvent> _eventsFor(
    List<MaintenanceEvent> events,
    DateTime day,
  ) {
    return events.where((e) => _sameDay(e.date, day)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<InventoryStore>();
    final events = _buildEvents(store);
    final dayEvents = _eventsFor(events, _selectedDay);
    final monthLabel = DateFormat('LLLL yyyy', 'ru').format(_focusedMonth);

    final content = ListView(
      padding: EdgeInsets.fromLTRB(20, widget.embedded ? 16 : 12, 20, 28),
      physics: const BouncingScrollPhysics(),
      children: [
        if (!widget.embedded) ...[
          Text(
            'Календарь ТО',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Обслуживание, калибровки и дедлайны',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 20),
        ],
        GlassCard(
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _focusedMonth = DateTime(
                          _focusedMonth.year,
                          _focusedMonth.month - 1,
                        );
                      });
                    },
                    icon: const Icon(PhosphorIconsBold.caretLeft, size: 18),
                  ),
                  Expanded(
                    child: Text(
                      monthLabel[0].toUpperCase() + monthLabel.substring(1),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _focusedMonth = DateTime(
                          _focusedMonth.year,
                          _focusedMonth.month + 1,
                        );
                      });
                    },
                    icon: const Icon(PhosphorIconsBold.caretRight, size: 18),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс']
                    .map(
                      (d) => Expanded(
                        child: Text(
                          d,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 10),
              _MonthGrid(
                month: _focusedMonth,
                selected: _selectedDay,
                eventDays: {
                  for (final e in events)
                    DateTime(e.date.year, e.date.month, e.date.day),
                },
                onSelect: (day) => setState(() => _selectedDay = day),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        SectionHeader(
          title:
              '${DateFormat('d MMMM', 'ru').format(_selectedDay)} · ${dayEvents.length} соб.',
        ),
        const SizedBox(height: 12),
        if (dayEvents.isEmpty)
          GlassCard(
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    PhosphorIconsBold.calendarBlank,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Text(
                    'На этот день обслуживаний нет',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          )
        else
          ...dayEvents.map(
            (event) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GlassCard(
                padding: const EdgeInsets.all(14),
                onTap: event.equipmentId == null
                    ? null
                    : () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => EquipmentDetailScreen(
                              equipmentId: event.equipmentId!,
                            ),
                          ),
                        );
                      },
                child: Row(
                  children: [
                    Container(
                      width: 4,
                      height: 54,
                      decoration: BoxDecoration(
                        color: event.color,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            event.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            event.equipmentName,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            event.timeLabel,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: event.color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        event.type,
                        style: TextStyle(
                          color: event.color,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );

    if (widget.embedded) return content;
    return Scaffold(body: SafeArea(child: content));
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.month,
    required this.selected,
    required this.eventDays,
    required this.onSelect,
  });

  final DateTime month;
  final DateTime selected;
  final Set<DateTime> eventDays;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final first = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final startWeekday = first.weekday; // 1 = Mon
    final totalCells = ((startWeekday - 1) + daysInMonth + 6) ~/ 7 * 7;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: totalCells,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
      ),
      itemBuilder: (context, index) {
        final dayNumber = index - (startWeekday - 1) + 1;
        if (dayNumber < 1 || dayNumber > daysInMonth) {
          return const SizedBox.shrink();
        }
        final day = DateTime(month.year, month.month, dayNumber);
        final isSelected = day.year == selected.year &&
            day.month == selected.month &&
            day.day == selected.day;
        final hasEvent = eventDays.any(
          (d) => d.year == day.year && d.month == day.month && d.day == day.day,
        );
        final isToday = DateUtils.isSameDay(day, DateTime.now());

        return GestureDetector(
          onTap: () => onSelect(day),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.neon : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: isToday && !isSelected
                  ? Border.all(color: AppColors.neon.withValues(alpha: 0.5))
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$dayNumber',
                  style: TextStyle(
                    color: isSelected ? Colors.black : AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    color: hasEvent
                        ? (isSelected ? Colors.black : AppColors.neon)
                        : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
