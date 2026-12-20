import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';

import '../../data/auth_store.dart';
import '../../data/inventory_store.dart';
import '../../navigation/app_navigation.dart';
import '../../theme/app_colors.dart';
import '../../widgets/glass_card.dart';
import 'profile_detail_screens.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => page),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Выход'),
          content: const Text(
            'Выйти из аккаунта? Данные учёта на устройстве сохранятся.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Выйти'),
            ),
          ],
        );
      },
    );
    if (confirmed == true && context.mounted) {
      context.read<AppNavigation>().goTo(0);
      await context.read<AuthStore>().logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<InventoryStore>();
    final auth = context.watch<AuthStore>();
    final user = auth.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Сессия не активна')),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          physics: const BouncingScrollPhysics(),
          children: [
            Text(
              'Профиль',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
            ),
            const SizedBox(height: 20),
            GlassCard(
              gradient: LinearGradient(
                colors: [
                  AppColors.neon.withValues(alpha: 0.18),
                  AppColors.card,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              child: Column(
                children: [
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.neon, width: 2),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF2A2A2A), Color(0xFF111111)],
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      user.initials,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: AppColors.neon,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    user.fullName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 22,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      _StatPill(
                        value: '${store.totalCount}',
                        label: 'единиц',
                      ),
                      const SizedBox(width: 10),
                      _StatPill(
                        value: '${store.activeCount}',
                        label: 'в работе',
                      ),
                      const SizedBox(width: 10),
                      _StatPill(
                        value: '${store.repairCount}',
                        label: 'ремонт',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Доступ роли «${user.role}»',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...auth.access.descriptions.map(
                    (line) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('•  ', style: TextStyle(color: AppColors.neon)),
                          Expanded(
                            child: Text(
                              line,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _MenuGroup(
              items: [
                _MenuItemData(
                  icon: PhosphorIconsBold.userCircle,
                  title: 'Мой аккаунт',
                  subtitle: '@${user.login} · ${user.role}',
                  onTap: () => _open(context, const AccountScreen()),
                ),
                _MenuItemData(
                  icon: PhosphorIconsBold.mapPin,
                  title: 'Склады и локации',
                  subtitle: '${MockLocations.count(store)} площадок',
                  onTap: () => _open(context, const LocationsScreen()),
                ),
                if (auth.access.canExportReports)
                  _MenuItemData(
                    icon: PhosphorIconsBold.export,
                    title: 'Экспорт отчётов',
                    subtitle: 'Сохранить документ Word',
                    onTap: () => _open(context, const ExportReportsScreen()),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            _MenuGroup(
              items: [
                _MenuItemData(
                  icon: PhosphorIconsBold.bell,
                  title: 'Уведомления',
                  subtitle: 'ТО и гарантии',
                  onTap: () => _open(context, const NotificationsScreen()),
                ),
                _MenuItemData(
                  icon: PhosphorIconsBold.clockCountdown,
                  title: 'Напоминания',
                  subtitle: 'Срок напоминания',
                  onTap: () => _open(context, const RemindersScreen()),
                ),
                _MenuItemData(
                  icon: PhosphorIconsBold.palette,
                  title: 'Тема',
                  subtitle: 'Neon Dark',
                  onTap: () => _open(context, const ThemeInfoScreen()),
                ),
                _MenuItemData(
                  icon: PhosphorIconsBold.question,
                  title: 'Помощь',
                  subtitle: 'FAQ по приложению',
                  onTap: () => _open(context, const HelpScreen()),
                ),
              ],
            ),
            const SizedBox(height: 18),
            GlassCard(
              onTap: () => _logout(context),
              child: const Row(
                children: [
                  Icon(PhosphorIconsBold.signOut, color: AppColors.red),
                  SizedBox(width: 12),
                  Text(
                    'Выйти из аккаунта',
                    style: TextStyle(
                      color: AppColors.red,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MockLocations {
  static int count(InventoryStore store) {
    final set = <String>{};
    for (final item in store.items) {
      set.add('${item.building}|${item.room}');
    }
    return set.length;
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.28),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 18,
                color: AppColors.neon,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItemData {
  const _MenuItemData({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
}

class _MenuGroup extends StatelessWidget {
  const _MenuGroup({required this.items});

  final List<_MenuItemData> items;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              leading: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(items[i].icon, size: 20, color: AppColors.neon),
              ),
              title: Text(
                items[i].title,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                items[i].subtitle,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              trailing: const Icon(
                PhosphorIconsBold.caretRight,
                size: 16,
                color: AppColors.textMuted,
              ),
              onTap: items[i].onTap,
            ),
            if (i != items.length - 1)
              const Divider(height: 1, indent: 70, endIndent: 16),
          ],
        ],
      ),
    );
  }
}
