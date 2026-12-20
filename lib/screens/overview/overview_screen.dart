import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';

import '../../data/auth_store.dart';
import '../../data/inventory_store.dart';
import '../../data/mock_data.dart';
import '../../models/equipment.dart';
import '../../navigation/app_navigation.dart';
import '../../theme/app_colors.dart';
import '../../widgets/circular_progress_ring.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/neon_button.dart';
import '../../widgets/section_header.dart';
import '../equipment/equipment_detail_screen.dart';
import '../equipment/equipment_form_screen.dart';
import '../maintenance/maintenance_timer_screen.dart';
import '../profile/profile_detail_screens.dart';

class OverviewScreen extends StatelessWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<InventoryStore>();
    final auth = context.watch<AuthStore>();
    final user = auth.currentUser;
    final access = auth.access;
    final goals = MockData.categoryGoals;
    final urgent = store.urgentItems.take(3).toList();
    final greetingName = user?.firstName ?? 'пользователь';

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Привет, $greetingName',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.6,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                store.isRemote
                                    ? 'Синхронизация с сервером активна'
                                    : 'Локальные данные · сохранено на устройстве',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _IconBadge(
                          icon: PhosphorIconsBold.bell,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    const NotificationsListScreen(),
                              ),
                            );
                          },
                          showDot: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    if (access.canViewEquipment) ...[
                      SectionHeader(
                        title: 'Категории',
                        actionLabel: 'Все',
                        onAction: () => context.read<AppNavigation>().goTo(1),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 168,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: goals.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 12),
                          itemBuilder: (context, index) {
                            final goal = goals[index];
                            return _GoalCard(
                              goal: goal,
                              onTap: () {
                                store.setSearchQuery(goal.title);
                                context.read<AppNavigation>().goTo(1);
                              },
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 22),
                    ],
                    if (access.canManageEquipment) ...[
                      NeonButton(
                        label: 'Добавить оборудование',
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const EquipmentFormScreen(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (access.canInventory || access.canViewReports) ...[
                      Row(
                        children: [
                          if (access.canInventory)
                            Expanded(
                              child: _QuickAction(
                                icon: PhosphorIconsBold.clipboardText,
                                label: 'Инвентаризация',
                                onTap: () =>
                                    context.read<AppNavigation>().goTo(2),
                              ),
                            ),
                          if (access.canInventory && access.canViewReports)
                            const SizedBox(width: 10),
                          if (access.canViewReports)
                            Expanded(
                              child: _QuickAction(
                                icon: PhosphorIconsBold.chartPieSlice,
                                label: 'Отчёты',
                                onTap: () =>
                                    context.read<AppNavigation>().goTo(3),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 22),
                    ],
                    if (access.canInventory)
                      GlassCard(
                        child: Row(
                          children: [
                            CircularProgressRing(
                              progress: store.inspectTarget == 0
                                  ? 0
                                  : store.inspectedToday / store.inspectTarget,
                              centerLabel:
                                  '${store.inspectedToday}/${store.inspectTarget}',
                              subtitle: 'проверено\nсегодня',
                              size: 120,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Инвентаризация',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 17,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${store.activeCount} в работе · ${store.repairCount} в ремонте',
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      height: 1.35,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _MiniAction(
                                          icon: PhosphorIconsBold.clipboardText,
                                          label: 'К проверке',
                                          onTap: () => context
                                              .read<AppNavigation>()
                                              .goTo(2),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: _MiniAction(
                                          icon: PhosphorIconsBold.timer,
                                          label: 'Таймер ТО',
                                          onTap: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute<void>(
                                                builder: (_) =>
                                                    const MaintenanceTimerScreen(),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (access.canInventory) const SizedBox(height: 22),
                    const SizedBox(height: 22),
                    const SectionHeader(title: 'Требует внимания'),
                    const SizedBox(height: 12),
                    if (urgent.isEmpty)
                      const GlassCard(
                        child: Text(
                          'Сейчас нет срочных позиций — парк в порядке.',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
              sliver: SliverList.separated(
                itemCount: urgent.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final item = urgent[index];
                  return GlassCard(
                    padding: const EdgeInsets.all(14),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              EquipmentDetailScreen(equipmentId: item.id),
                        ),
                      );
                    },
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            item.imageEmoji,
                            style: const TextStyle(fontSize: 22),
                          ),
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
                                '${item.status.label} · ${item.location}',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: item.priority.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.goal, required this.onTap});

  final EquipmentCategoryGoal goal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          width: 168,
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: goal.color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(goal.icon, color: goal.color, size: 17),
                  ),
                  const Spacer(),
                  Text(
                    '${(goal.progress * 100).round()}%',
                    style: TextStyle(
                      color: goal.color,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                goal.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
              ),
              const SizedBox(height: 2),
              Text(
                goal.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: goal.progress,
                  minHeight: 6,
                  backgroundColor: AppColors.surfaceElevated,
                  valueColor: AlwaysStoppedAnimation<Color>(goal.color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.neon, size: 18),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniAction extends StatelessWidget {
  const _MiniAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            Icon(icon, size: 14, color: AppColors.neon),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({
    required this.icon,
    required this.onTap,
    this.showDot = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Icon(icon, size: 20, color: AppColors.textPrimary),
          ),
          if (showDot)
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.neon,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
