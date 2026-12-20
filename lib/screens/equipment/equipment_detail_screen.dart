import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';

import '../../data/auth_store.dart';
import '../../data/inventory_store.dart';
import '../../data/mock_data.dart';
import '../../models/equipment.dart';
import '../../theme/app_colors.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/status_chip.dart';
import 'equipment_form_screen.dart';

class EquipmentDetailScreen extends StatelessWidget {
  const EquipmentDetailScreen({super.key, required this.equipmentId});

  final String equipmentId;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<InventoryStore>();
    final access = context.watch<AuthStore>().access;
    final equipment = store.findById(equipmentId);
    if (equipment == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Карточка')),
        body: const Center(child: Text('Оборудование не найдено')),
      );
    }

    final dateFormat = DateFormat('d MMM yyyy', 'ru');
    final money = NumberFormat.currency(
      locale: 'ru',
      symbol: '₽',
      decimalDigits: 0,
    );
    final actions = <Widget>[
      if (access.canManageEquipment || access.canTransfers)
        Expanded(
          child: _ActionButton(
            icon: PhosphorIconsBold.userSwitch,
            label: 'Сотрудник',
            onTap: () => _assign(context, equipment),
          ),
        ),
      if (access.canTransfers)
        Expanded(
          child: _ActionButton(
            icon: PhosphorIconsBold.arrowsLeftRight,
            label: 'Переместить',
            onTap: () => _transfer(context, equipment),
          ),
        ),
      if (access.canRepairs)
        Expanded(
          child: _ActionButton(
            icon: PhosphorIconsBold.wrench,
            label: 'Ремонт',
            onTap: () => _repair(context, equipment),
          ),
        ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Карточка'),
        actions: [
          if (access.canManageEquipment)
            IconButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => EquipmentFormScreen(initial: equipment),
                  ),
                );
              },
              icon: const Icon(PhosphorIconsBold.pencilSimple),
            ),
          if (access.canManageEquipment)
            IconButton(
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    backgroundColor: AppColors.surface,
                    title: const Text('Удалить?'),
                    content: Text(
                      'Удалить «${equipment.name}» из учёта? Действие нельзя отменить.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Отмена'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Удалить'),
                      ),
                    ],
                  ),
                );
                if (confirmed != true || !context.mounted) return;
                try {
                  await store.removeEquipment(equipment.id);
                  if (!context.mounted) return;
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Оборудование удалено')),
                  );
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Ошибка удаления: $e')),
                  );
                }
              },
              icon: const Icon(PhosphorIconsBold.trash, color: AppColors.red),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          GlassCard(
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    equipment.imageEmoji,
                    style: const TextStyle(fontSize: 34),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  equipment.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 24,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  equipment.inventoryNumber,
                  style: const TextStyle(
                    color: AppColors.neon,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Штрихкод: ${equipment.barcode}',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    StatusChip(
                      label: equipment.status.label,
                      color: equipment.status.color,
                    ),
                    StatusChip(
                      label: equipment.condition.label,
                      color: equipment.condition.color,
                    ),
                    StatusChip(
                      label: equipment.priority.label,
                      color: equipment.priority.color,
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                for (var i = 0; i < actions.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  actions[i],
                ],
              ],
            ),
          ],
          const SizedBox(height: 14),
          GlassCard(
            child: Column(
              children: [
                _InfoRow(
                  icon: PhosphorIconsBold.tag,
                  label: 'Категория',
                  value: equipment.category,
                ),
                const Divider(height: 24),
                _InfoRow(
                  icon: PhosphorIconsBold.mapPin,
                  label: 'Местоположение',
                  value: equipment.locationLabel,
                ),
                const Divider(height: 24),
                _InfoRow(
                  icon: PhosphorIconsBold.user,
                  label: 'Ответственный',
                  value: equipment.responsible,
                ),
                const Divider(height: 24),
                _InfoRow(
                  icon: PhosphorIconsBold.calendarBlank,
                  label: 'Дата покупки',
                  value: dateFormat.format(equipment.purchaseDate),
                ),
                const Divider(height: 24),
                _InfoRow(
                  icon: PhosphorIconsBold.coins,
                  label: 'Стоимость',
                  value: money.format(equipment.purchasePrice),
                ),
                if (equipment.nextMaintenance != null) ...[
                  const Divider(height: 24),
                  _InfoRow(
                    icon: PhosphorIconsBold.wrench,
                    label: 'Следующее ТО',
                    value: dateFormat.format(equipment.nextMaintenance!),
                  ),
                ],
                if (equipment.warrantyUntil != null) ...[
                  const Divider(height: 24),
                  _InfoRow(
                    icon: PhosphorIconsBold.shieldCheck,
                    label: 'Гарантия до',
                    value: dateFormat.format(equipment.warrantyUntil!),
                  ),
                ],
              ],
            ),
          ),
          if (equipment.notes.isNotEmpty) ...[
            const SizedBox(height: 14),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Заметки',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    equipment.notes,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'История по устройству',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                ...() {
                  final itemHistory = store.history
                      .where((h) => h.equipmentId == equipment.id)
                      .take(8)
                      .toList();
                  if (itemHistory.isEmpty) {
                    return [
                      const Text(
                        'Пока нет операций по этому устройству.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ];
                  }
                  return itemHistory
                      .map(
                        (h) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(h.type.icon, size: 16, color: h.type.color),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      h.type.label,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                                    Text(
                                      h.description,
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList();
                }(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _assign(BuildContext context, Equipment equipment) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            const Text(
              'Закрепить за сотрудником',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
            const SizedBox(height: 12),
            ...MockData.employees.map(
              (e) => ListTile(
                title: Text(e),
                trailing: e == equipment.responsible
                    ? const Icon(PhosphorIconsBold.check, color: AppColors.neon)
                    : null,
                onTap: () => Navigator.pop(context, e),
              ),
            ),
          ],
        );
      },
    );
    if (selected == null || !context.mounted) return;
    await context.read<InventoryStore>().assignEmployee(equipment.id, selected);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Закреплено за $selected')),
    );
  }

  Future<void> _transfer(BuildContext context, Equipment equipment) async {
    var kind = equipment.locationKind;
    var building = equipment.building;
    var room = equipment.room;
    final commentController = TextEditingController();

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                16 + MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Перемещение',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Сейчас: ${equipment.locationLabel}',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: LocationKind.values.map((k) {
                      return ChoiceChip(
                        label: Text(k.label),
                        selected: kind == k,
                        onSelected: (_) => setModalState(() => kind = k),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 8),
                  InputDecorator(
                    decoration: const InputDecoration(labelText: 'Корпус'),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: MockData.buildings.contains(building)
                            ? building
                            : MockData.buildings.first,
                        isExpanded: true,
                        dropdownColor: AppColors.surfaceElevated,
                        items: MockData.buildings
                            .map(
                              (b) =>
                                  DropdownMenuItem(value: b, child: Text(b)),
                            )
                            .toList(),
                        onChanged: (v) =>
                            setModalState(() => building = v!),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  InputDecorator(
                    decoration: const InputDecoration(labelText: 'Кабинет'),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: MockData.rooms.contains(room)
                            ? room
                            : MockData.rooms.first,
                        isExpanded: true,
                        dropdownColor: AppColors.surfaceElevated,
                        items: MockData.rooms
                            .map(
                              (r) =>
                                  DropdownMenuItem(value: r, child: Text(r)),
                            )
                            .toList(),
                        onChanged: (v) => setModalState(() => room = v!),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: commentController,
                    decoration: const InputDecoration(labelText: 'Комментарий'),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Оформить перемещение'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    if (confirmed != true || !context.mounted) return;
    await context.read<InventoryStore>().transferEquipment(
          equipmentId: equipment.id,
          locationKind: kind,
          building: building,
          room: room,
          comment: commentController.text.trim(),
        );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Перемещение оформлено')),
    );
  }

  Future<void> _repair(BuildContext context, Equipment equipment) async {
    final titleController = TextEditingController(text: 'Неисправность');
    final descController = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Заявка на ремонт'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Тема'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: descController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Описание'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Создать'),
            ),
          ],
        );
      },
    );
    if (ok != true || !context.mounted) return;
    await context.read<InventoryStore>().openRepair(
          equipmentId: equipment.id,
          title: titleController.text.trim(),
          description: descController.text.trim(),
        );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Заявка на ремонт создана')),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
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
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            children: [
              Icon(icon, color: AppColors.neon, size: 20),
              const SizedBox(height: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 18, color: AppColors.neon),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
