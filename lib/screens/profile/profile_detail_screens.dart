import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';

import '../../data/auth_store.dart';
import '../../data/inventory_store.dart';
import '../../data/mock_data.dart';
import '../../data/settings_store.dart';
import '../../models/equipment.dart';
import '../../services/report_exporter.dart';
import '../../theme/app_colors.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/neon_button.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  String _role = AppRoles.all.first;
  bool _saving = false;
  bool _filled = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _emailController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_filled) return;
    final user = context.read<AuthStore>().currentUser;
    if (user == null) return;
    _nameController.text = user.fullName;
    _role = AppRoles.normalize(user.role);
    _emailController.text = user.email;
    _filled = true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await context.read<AuthStore>().updateProfile(
          fullName: _nameController.text.trim(),
          role: _role,
          email: _emailController.text.trim(),
        );
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Профиль сохранён')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthStore>().currentUser!;
    return Scaffold(
      appBar: AppBar(title: const Text('Мой аккаунт')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Логин: @${user.login}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'ФИО',
                    prefixIcon: Icon(PhosphorIconsBold.identificationCard),
                  ),
                ),
                const SizedBox(height: 12),
                InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Должность',
                    prefixIcon: Icon(PhosphorIconsBold.briefcase),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _role,
                      isExpanded: true,
                      dropdownColor: AppColors.surfaceElevated,
                      items: AppRoles.all
                          .map(
                            (role) => DropdownMenuItem(
                              value: role,
                              child: Text(role),
                            ),
                          )
                          .toList(),
                      onChanged: _saving
                          ? null
                          : (value) {
                              if (value == null) return;
                              setState(() => _role = value);
                            },
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(PhosphorIconsBold.envelope),
                  ),
                ),
                const SizedBox(height: 18),
                NeonButton(
                  label: _saving ? 'Сохранение…' : 'Сохранить',
                  icon: PhosphorIconsBold.check,
                  onPressed: _saving ? null : _save,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class LocationsScreen extends StatelessWidget {
  const LocationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<InventoryStore>();
    final counts = <String, int>{};
    for (final item in store.items) {
      final key = '${item.building} · ${item.room}';
      counts[key] = (counts[key] ?? 0) + 1;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Склады и локации')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          const Text(
            'Корпуса',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 10),
          ...MockData.buildings.map(
            (b) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GlassCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const Icon(PhosphorIconsBold.buildings, color: AppColors.neon),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        b,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text(
                      '${store.items.where((e) => e.building == b).length} ед.',
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Кабинеты и зоны',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 10),
          ...counts.entries.map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GlassCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const Icon(PhosphorIconsBold.mapPin, color: AppColors.blue),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        e.key,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text(
                      '${e.value}',
                      style: const TextStyle(
                        color: AppColors.neon,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ExportReportsScreen extends StatefulWidget {
  const ExportReportsScreen({super.key});

  @override
  State<ExportReportsScreen> createState() => _ExportReportsScreenState();
}

class _ExportReportsScreenState extends State<ExportReportsScreen> {
  String? _busyType;

  Future<void> _export(String type) async {
    if (_busyType != null) return;
    setState(() => _busyType = type);
    try {
      final store = context.read<InventoryStore>();
      final author = context.read<AuthStore>().currentUser?.fullName;
      final report = store.buildReport(type: type, author: author);
      final file = await ReportExporter.exportAndShare(
        title: type,
        body: report,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Документ сохранён: ${file.uri.pathSegments.last}',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Не удалось сохранить отчёт: $e')),
      );
    } finally {
      if (mounted) setState(() => _busyType = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    const types = [
      'Полный реестр',
      'По состоянию',
      'Ремонты',
      'Перемещения',
      'Инвентаризация',
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Экспорт отчётов')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          const GlassCard(
            child: Text(
              'Каждый отчёт сохраняется как документ Word (.doc). '
              'После сохранения откроется окно «Поделиться» — можно открыть в Word, '
              'сохранить в «Файлы» или отправить преподавателю.',
              style: TextStyle(color: AppColors.textSecondary, height: 1.4),
            ),
          ),
          const SizedBox(height: 14),
          ...types.map(
            (type) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: NeonButton(
                label: _busyType == type ? 'Сохранение…' : type,
                icon: PhosphorIconsBold.fileDoc,
                onPressed: _busyType == null ? () => _export(type) : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsStore>();
    return Scaffold(
      appBar: AppBar(title: const Text('Уведомления')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          GlassCard(
            padding: EdgeInsets.zero,
            child: SwitchListTile(
              value: settings.notificationsEnabled,
              activeThumbColor: Colors.black,
              activeTrackColor: AppColors.neon,
              title: const Text(
                'Уведомления включены',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text('ТО, гарантии, ремонты'),
              onChanged: settings.setNotifications,
            ),
          ),
          const SizedBox(height: 12),
          const GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Типы событий',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 10),
                _Bullet('Приближается плановое ТО'),
                _Bullet('Истекает гарантия'),
                _Bullet('Открыта заявка на ремонт'),
                _Bullet('Оборудование не найдено при инвентаризации'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsStore>();
    return Scaffold(
      appBar: AppBar(title: const Text('Напоминания')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          GlassCard(
            padding: EdgeInsets.zero,
            child: SwitchListTile(
              value: settings.remindersEnabled,
              activeThumbColor: Colors.black,
              activeTrackColor: AppColors.neon,
              title: const Text(
                'Напоминания',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text('Заранее предупреждать о событиях'),
              onChanged: settings.setReminders,
            ),
          ),
          const SizedBox(height: 12),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'За сколько дней напоминать',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [1, 3, 7, 14].map((days) {
                    final selected = settings.remindDaysBefore == days;
                    return ChoiceChip(
                      label: Text('$days дн.'),
                      selected: selected,
                      selectedColor: AppColors.neonSoft,
                      labelStyle: TextStyle(
                        color: selected ? AppColors.neon : AppColors.textSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                      onSelected: (_) => settings.setRemindDays(days),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ThemeInfoScreen extends StatelessWidget {
  const ThemeInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Тема')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          GlassCard(
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.neon,
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Neon Dark',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Тёмная тема с акцентом #D4FF00',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                const Icon(PhosphorIconsBold.checkCircle, color: AppColors.neon),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const GlassCard(
            child: Text(
              'Тёмная тема с неоновым акцентом — основной стиль приложения. Светлая тема пока не подключена.',
              style: TextStyle(color: AppColors.textSecondary, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const faqs = [
      (
        'Как добавить оборудование?',
        'Откройте вкладку «Оборудование» или «Обзор» и нажмите «Добавить оборудование».'
      ),
      (
        'Как найти по штрихкоду?',
        'В поиске на вкладке «Оборудование» введите штрихкод, например 4601234567890.'
      ),
      (
        'Как оформить перемещение?',
        'Откройте карточку устройства → «Переместить» или смотрите историю во вкладке «Операции».'
      ),
      (
        'Как провести инвентаризацию?',
        'Вкладка «Операции» → «Инвентаризация» → «Начать» → отмечайте найденное/не найденное.'
      ),
      (
        'Где отчёты?',
        'Вкладка «Отчёты» или Профиль → «Экспорт отчётов». Документ сохраняется в формате Word (.doc).'
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Помощь')),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        itemCount: faqs.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final faq = faqs[index];
          return GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  faq.$1,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  faq.$2,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class NotificationsListScreen extends StatelessWidget {
  const NotificationsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<InventoryStore>();
    final settings = context.watch<SettingsStore>();
    final items = <(String, String, Color)>[];

    if (!settings.notificationsEnabled) {
      items.add((
        'Выключено',
        'Уведомления отключены в настройках профиля.',
        AppColors.textMuted,
      ));
    } else {
      for (final repair in store.openRepairs.take(3)) {
        items.add((
          'Ремонт',
          '${repair.equipmentName} — ${repair.title}',
          AppColors.orange,
        ));
      }
      for (final item in store.items.where(
        (e) => e.status == EquipmentStatus.missing,
      )) {
        items.add((
          'Инвентаризация',
          '${item.name} отмечен как пропавший',
          AppColors.red,
        ));
      }
      final soon = DateTime.now().add(Duration(days: settings.remindDaysBefore));
      for (final item in store.items.where(
        (e) =>
            e.warrantyUntil != null &&
            e.warrantyUntil!.isBefore(soon) &&
            e.warrantyUntil!.isAfter(DateTime.now()),
      )) {
        items.add((
          'Гарантия',
          'Скоро истекает гарантия: ${item.name}',
          AppColors.blue,
        ));
      }
      for (final item in store.items.where(
        (e) =>
            e.nextMaintenance != null &&
            e.nextMaintenance!.isBefore(soon) &&
            e.nextMaintenance!.isAfter(
              DateTime.now().subtract(const Duration(days: 1)),
            ),
      )) {
        items.add((
          'ТО',
          'Приближается обслуживание: ${item.name}',
          AppColors.neon,
        ));
      }
      items.add((
        'Парк',
        'Всего единиц на учёте: ${store.totalCount}',
        AppColors.neon,
      ));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Уведомления')),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final item = items[index];
          return GlassCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  margin: const EdgeInsets.only(top: 5),
                  decoration: BoxDecoration(
                    color: item.$3,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.$1,
                        style: TextStyle(
                          color: item.$3,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.$2,
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('•  ', style: TextStyle(color: AppColors.neon)),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
