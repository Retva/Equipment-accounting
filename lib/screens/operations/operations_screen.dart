import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';

import '../../data/auth_store.dart';
import '../../data/inventory_store.dart';
import '../../data/role_access.dart';
import '../../models/equipment.dart';
import '../../navigation/app_navigation.dart';
import '../../theme/app_colors.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/neon_button.dart';
import '../../widgets/status_chip.dart';
import '../calendar/calendar_screen.dart';
import '../equipment/equipment_detail_screen.dart';

class _OpTab {
  const _OpTab(this.label, this.child);
  final String label;
  final Widget child;
}

class OperationsScreen extends StatefulWidget {
  const OperationsScreen({super.key});

  @override
  State<OperationsScreen> createState() => _OperationsScreenState();
}

class _OperationsScreenState extends State<OperationsScreen>
    with TickerProviderStateMixin {
  TabController? _tabs;
  List<_OpTab> _items = const [];

  List<_OpTab> _buildTabs(RoleAccess access) {
    return [
      if (access.canInventory)
        const _OpTab('Инвентаризация', _InventoryTab()),
      if (access.canTransfers || access.canViewOperations)
        const _OpTab('Перемещения', _TransfersTab()),
      if (access.canRepairs || access.canViewOperations)
        const _OpTab('Ремонты', _RepairsTab()),
      if (access.canViewOperations)
        const _OpTab('Календарь', CalendarScreen(embedded: true)),
      if (access.canViewOperations)
        const _OpTab('История', _HistoryTab()),
    ];
  }

  void _ensureController(List<_OpTab> items) {
    final labels = items.map((e) => e.label).join('|');
    final current = _items.map((e) => e.label).join('|');
    if (_tabs != null && labels == current) return;
    _tabs?.dispose();
    _items = items;
    _tabs = TabController(length: items.length, vsync: this);
  }

  @override
  void dispose() {
    _tabs?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final access = context.watch<AuthStore>().access;
    final items = _buildTabs(access);
    _ensureController(items);

    if (items.isEmpty) {
      return const Scaffold(
        body: SafeArea(
          child: EmptyState(
            title: 'Нет доступных операций',
            subtitle: 'Для вашей должности этот раздел недоступен.',
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Text(
                'Операции',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
              ),
            ),
            const SizedBox(height: 4),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Доступные действия зависят от вашей должности',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: 12),
            TabBar(
              controller: _tabs,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              labelColor: AppColors.neon,
              unselectedLabelColor: AppColors.textMuted,
              indicatorColor: AppColors.neon,
              tabs: [for (final item in items) Tab(text: item.label)],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabs,
                children: [for (final item in items) item.child],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InventoryTab extends StatelessWidget {
  const _InventoryTab();

  @override
  Widget build(BuildContext context) {
    final store = context.watch<InventoryStore>();
    final progress = store.totalCount == 0
        ? 0.0
        : store.inventoryCheckedCount / store.totalCount;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                store.inventorySessionActive
                    ? 'Сессия инвентаризации активна'
                    : 'Инвентаризация парка',
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                'Проверено ${store.inventoryCheckedCount} из ${store.totalCount} · '
                'найдено ${store.inventoryFoundCount} · '
                'не найдено ${store.inventoryMissingCount}',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progress.clamp(0, 1),
                  minHeight: 8,
                  backgroundColor: AppColors.surfaceElevated,
                  valueColor: const AlwaysStoppedAnimation(AppColors.neon),
                ),
              ),
              const SizedBox(height: 16),
              if (!store.inventorySessionActive)
                NeonButton(
                  label: 'Начать инвентаризацию',
                  icon: PhosphorIconsBold.clipboardText,
                  onPressed: store.startInventorySession,
                )
              else
                NeonButton(
                  label: 'Завершить сессию',
                  icon: PhosphorIconsBold.check,
                  onPressed: () => store.finishInventorySession(),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ...store.items.map((item) {
          final check = store.inventoryCheckFor(item.id);
          final checked = check?.checkedAt != null;
          final found = check?.found ?? false;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GlassCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${item.inventoryNumber} · ${item.barcode}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!store.inventorySessionActive)
                    StatusChip(
                      label: item.status.label,
                      color: item.status.color,
                      compact: true,
                    )
                  else ...[
                    if (checked)
                      Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: StatusChip(
                          label: found ? 'Найдено' : 'Не найдено',
                          color: found ? AppColors.success : AppColors.red,
                          compact: true,
                        ),
                      ),
                    IconButton(
                      tooltip: 'Найдено',
                      onPressed: () async =>
                          store.markInventoryFound(item.id, found: true),
                      icon: Icon(
                        PhosphorIconsBold.checkCircle,
                        color: checked && found
                            ? AppColors.success
                            : AppColors.textMuted,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Не найдено',
                      onPressed: () async =>
                          store.markInventoryFound(item.id, found: false),
                      icon: Icon(
                        PhosphorIconsBold.xCircle,
                        color: checked && !found
                            ? AppColors.red
                            : AppColors.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _TransfersTab extends StatelessWidget {
  const _TransfersTab();

  @override
  Widget build(BuildContext context) {
    final store = context.watch<InventoryStore>();
    final access = context.watch<AuthStore>().access;
    final format = DateFormat('d MMM, HH:mm', 'ru');
    if (store.transfers.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            EmptyState(
              icon: PhosphorIconsBold.arrowsLeftRight,
              title: 'Перемещений пока нет',
              subtitle: access.canTransfers
                  ? 'Откройте карточку оборудования и нажмите «Переместить».'
                  : 'Для вашей должности доступен только просмотр истории.',
            ),
            if (access.canTransfers) ...[
              const SizedBox(height: 16),
              NeonButton(
                label: 'К списку техники',
                icon: PhosphorIconsBold.package,
                onPressed: () => context.read<AppNavigation>().goTo(1),
              ),
            ],
          ],
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      itemCount: store.transfers.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final t = store.transfers[index];
        return GlassCard(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    EquipmentDetailScreen(equipmentId: t.equipmentId),
              ),
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t.equipmentName,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                '${t.fromLabel} → ${t.toLabel}',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              if (t.comment.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(t.comment, style: const TextStyle(fontSize: 12)),
              ],
              const SizedBox(height: 8),
              Text(
                format.format(t.createdAt),
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RepairsTab extends StatelessWidget {
  const _RepairsTab();

  @override
  Widget build(BuildContext context) {
    final store = context.watch<InventoryStore>();
    final access = context.watch<AuthStore>().access;
    if (store.repairs.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            EmptyState(
              icon: PhosphorIconsBold.wrench,
              title: 'Заявок на ремонт нет',
              subtitle: access.canRepairs
                  ? 'Создайте заявку из карточки оборудования → «Ремонт».'
                  : 'Для вашей должности доступен только просмотр заявок.',
            ),
            if (access.canRepairs) ...[
              const SizedBox(height: 16),
              NeonButton(
                label: 'К списку техники',
                icon: PhosphorIconsBold.package,
                onPressed: () => context.read<AppNavigation>().goTo(1),
              ),
            ],
          ],
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      itemCount: store.repairs.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final r = store.repairs[index];
        return GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      r.title,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  StatusChip(
                    label: r.status.label,
                    color: r.status.color,
                    compact: true,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                r.equipmentName,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 6),
              Text(r.description),
              if (access.canRepairs && r.status != RepairStatus.closed) ...[
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => store.closeRepair(r.id),
                    child: const Text('Закрыть ремонт'),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _HistoryTab extends StatelessWidget {
  const _HistoryTab();

  @override
  Widget build(BuildContext context) {
    final store = context.watch<InventoryStore>();
    final format = DateFormat('d MMM, HH:mm', 'ru');
    if (store.history.isEmpty) {
      return const EmptyState(
        icon: PhosphorIconsBold.clockCounterClockwise,
        title: 'История пуста',
        subtitle:
            'Здесь появятся все операции: добавление, перемещения, ремонты.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      itemCount: store.history.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final h = store.history[index];
        return GlassCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: h.type.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(h.type.icon, color: h.type.color, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${h.type.label} · ${h.equipmentName}',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      h.description,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${format.format(h.createdAt)} · ${h.actor}',
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
