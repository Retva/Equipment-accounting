import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';

import '../../data/inventory_store.dart';
import '../../data/mock_data.dart';
import '../../models/equipment.dart';
import '../../theme/app_colors.dart';
import '../../widgets/neon_button.dart';

class EquipmentFormScreen extends StatefulWidget {
  const EquipmentFormScreen({super.key, this.initial});

  final Equipment? initial;

  bool get isEditing => initial != null;

  @override
  State<EquipmentFormScreen> createState() => _EquipmentFormScreenState();
}

class _EquipmentFormScreenState extends State<EquipmentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _inventoryController;
  late final TextEditingController _barcodeController;
  late final TextEditingController _priceController;
  late final TextEditingController _notesController;

  late String _category;
  late String _responsible;
  late String _building;
  late String _room;
  late LocationKind _locationKind;
  late EquipmentStatus _status;
  late EquipmentCondition _condition;
  late EquipmentPriority _priority;

  @override
  void initState() {
    super.initState();
    final e = widget.initial;
    _nameController = TextEditingController(text: e?.name ?? '');
    _inventoryController = TextEditingController(text: e?.inventoryNumber ?? '');
    _barcodeController = TextEditingController(text: e?.barcode ?? '');
    _priceController = TextEditingController(
      text: e == null ? '' : e.purchasePrice.toStringAsFixed(0),
    );
    _notesController = TextEditingController(text: e?.notes ?? '');
    _category = e?.category ?? MockData.categories.first;
    _responsible = e?.responsible ?? 'Евгений К.';
    _building = e?.building ?? MockData.buildings.first;
    _room = e?.room ?? MockData.rooms.first;
    _locationKind = e?.locationKind ?? LocationKind.office;
    _status = e?.status ?? EquipmentStatus.active;
    _condition = e?.condition ?? EquipmentCondition.newItem;
    _priority = e?.priority ?? EquipmentPriority.medium;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _inventoryController.dispose();
    _barcodeController.dispose();
    _priceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final price =
        double.tryParse(_priceController.text.replaceAll(' ', '')) ?? 0;
    final base = widget.initial;
    final equipment = Equipment(
      id: base?.id ?? 'temp',
      name: _nameController.text.trim(),
      inventoryNumber: _inventoryController.text.trim(),
      barcode: _barcodeController.text.trim().isEmpty
          ? (base?.barcode ?? '')
          : _barcodeController.text.trim(),
      category: _category,
      status: _status,
      condition: _condition,
      priority: _priority,
      locationKind: _locationKind,
      building: _building,
      room: _room,
      responsible: _responsible,
      purchaseDate: base?.purchaseDate ?? DateTime.now(),
      purchasePrice: price,
      notes: _notesController.text.trim(),
      nextMaintenance:
          base?.nextMaintenance ?? DateTime.now().add(const Duration(days: 90)),
      warrantyUntil:
          base?.warrantyUntil ?? DateTime.now().add(const Duration(days: 365)),
      imageEmoji: _emojiForCategory(_category),
    );

    final store = context.read<InventoryStore>();
    try {
      if (widget.isEditing) {
        await store.updateEquipment(equipment);
      } else {
        await store.addEquipment(equipment);
      }
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isEditing ? 'Карточка сохранена' : 'Оборудование добавлено',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка: $e')),
      );
    }
  }

  String _emojiForCategory(String category) {
    return switch (category) {
      'Ноутбуки' => '💻',
      'Мониторы' => '🖥️',
      'Оргтехника' => '🖨️',
      'Мобильные' => '📱',
      'Сеть' => '📡',
      _ => '⌨️',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Редактирование' : 'Новое оборудование'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Название',
                prefixIcon: Icon(PhosphorIconsBold.package),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Укажите название' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _inventoryController,
              decoration: const InputDecoration(
                labelText: 'Инвентарный номер',
                prefixIcon: Icon(PhosphorIconsBold.hash),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Укажите номер' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _barcodeController,
              decoration: const InputDecoration(
                labelText: 'Штрихкод',
                prefixIcon: Icon(PhosphorIconsBold.barcode),
                hintText: 'Например 4601234567890',
              ),
            ),
            const SizedBox(height: 12),
            _DropdownField<String>(
              label: 'Категория',
              value: _category,
              items: MockData.categories,
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 12),
            _DropdownField<String>(
              label: 'Ответственный сотрудник',
              value: _responsible,
              items: MockData.employees,
              onChanged: (v) => setState(() => _responsible = v!),
            ),
            const SizedBox(height: 16),
            const Text('Местоположение', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: LocationKind.values.map((kind) {
                final selected = _locationKind == kind;
                return ChoiceChip(
                  label: Text(kind.label),
                  selected: selected,
                  selectedColor: AppColors.neonSoft,
                  labelStyle: TextStyle(
                    color: selected ? AppColors.neon : AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                  onSelected: (_) => setState(() => _locationKind = kind),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            _DropdownField<String>(
              label: 'Корпус / площадка',
              value: _building,
              items: MockData.buildings,
              onChanged: (v) => setState(() => _building = v!),
            ),
            const SizedBox(height: 12),
            _DropdownField<String>(
              label: 'Кабинет / зона',
              value: _room,
              items: MockData.rooms,
              onChanged: (v) => setState(() => _room = v!),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Стоимость, ₽',
                prefixIcon: Icon(PhosphorIconsBold.coins),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Статус', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: EquipmentStatus.values.map((status) {
                final selected = _status == status;
                return ChoiceChip(
                  label: Text(status.label),
                  selected: selected,
                  selectedColor: status.color.withValues(alpha: 0.25),
                  labelStyle: TextStyle(
                    color: selected ? status.color : AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                  onSelected: (_) => setState(() => _status = status),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            const Text('Состояние', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: EquipmentCondition.values.map((condition) {
                final selected = _condition == condition;
                return ChoiceChip(
                  label: Text(condition.label),
                  selected: selected,
                  selectedColor: condition.color.withValues(alpha: 0.25),
                  labelStyle: TextStyle(
                    color: selected ? condition.color : AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                  onSelected: (_) => setState(() => _condition = condition),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            const Text('Приоритет', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: EquipmentPriority.values.map((priority) {
                final selected = _priority == priority;
                return ChoiceChip(
                  label: Text(priority.label),
                  selected: selected,
                  selectedColor: priority.color.withValues(alpha: 0.25),
                  labelStyle: TextStyle(
                    color: selected ? priority.color : AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                  onSelected: (_) => setState(() => _priority = priority),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Заметки',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),
            NeonButton(
              label: widget.isEditing ? 'Сохранить изменения' : 'Добавить',
              icon: PhosphorIconsBold.check,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

class _DropdownField<T> extends StatelessWidget {
  const _DropdownField({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<T> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    final safeValue = items.contains(value) ? value : items.first;
    return InputDecorator(
      decoration: InputDecoration(labelText: label),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: safeValue,
          isExpanded: true,
          dropdownColor: AppColors.surfaceElevated,
          items: items
              .map(
                (item) => DropdownMenuItem<T>(
                  value: item,
                  child: Text('$item'),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
