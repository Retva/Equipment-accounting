import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

enum EquipmentStatus {
  active,
  inRepair,
  reserved,
  missing,
  decommissioned,
}

enum EquipmentCondition {
  newItem,
  good,
  worn,
  broken,
}

enum EquipmentPriority {
  high,
  medium,
  low,
}

enum LocationKind {
  building,
  office,
  warehouse,
}

enum OperationType {
  created,
  updated,
  assigned,
  transferred,
  repairOpened,
  repairClosed,
  inventoryChecked,
  inventoryMissing,
  deleted,
}

enum RepairStatus {
  open,
  inProgress,
  closed,
}

extension EquipmentStatusX on EquipmentStatus {
  String get label => switch (this) {
        EquipmentStatus.active => 'В работе',
        EquipmentStatus.inRepair => 'В ремонте',
        EquipmentStatus.reserved => 'Зарезервировано',
        EquipmentStatus.missing => 'Пропало',
        EquipmentStatus.decommissioned => 'Списано',
      };

  Color get color => switch (this) {
        EquipmentStatus.active => AppColors.success,
        EquipmentStatus.inRepair => AppColors.orange,
        EquipmentStatus.reserved => AppColors.blue,
        EquipmentStatus.missing => AppColors.red,
        EquipmentStatus.decommissioned => AppColors.textMuted,
      };
}

extension EquipmentConditionX on EquipmentCondition {
  String get label => switch (this) {
        EquipmentCondition.newItem => 'Новое',
        EquipmentCondition.good => 'Хорошее',
        EquipmentCondition.worn => 'Износ',
        EquipmentCondition.broken => 'Сломано',
      };

  Color get color => switch (this) {
        EquipmentCondition.newItem => AppColors.neon,
        EquipmentCondition.good => AppColors.blue,
        EquipmentCondition.worn => AppColors.orange,
        EquipmentCondition.broken => AppColors.red,
      };
}

extension EquipmentPriorityX on EquipmentPriority {
  String get label => switch (this) {
        EquipmentPriority.high => 'Высокий',
        EquipmentPriority.medium => 'Средний',
        EquipmentPriority.low => 'Низкий',
      };

  Color get color => switch (this) {
        EquipmentPriority.high => AppColors.red,
        EquipmentPriority.medium => AppColors.orange,
        EquipmentPriority.low => AppColors.blue,
      };
}

extension LocationKindX on LocationKind {
  String get label => switch (this) {
        LocationKind.building => 'Корпус',
        LocationKind.office => 'Кабинет',
        LocationKind.warehouse => 'Склад',
      };
}

extension OperationTypeX on OperationType {
  String get label => switch (this) {
        OperationType.created => 'Создание',
        OperationType.updated => 'Изменение',
        OperationType.assigned => 'Закрепление',
        OperationType.transferred => 'Перемещение',
        OperationType.repairOpened => 'Неисправность',
        OperationType.repairClosed => 'Ремонт закрыт',
        OperationType.inventoryChecked => 'Инвентаризация',
        OperationType.inventoryMissing => 'Не найдено',
        OperationType.deleted => 'Удаление',
      };

  Color get color => switch (this) {
        OperationType.created => AppColors.neon,
        OperationType.updated => AppColors.blue,
        OperationType.assigned => AppColors.purple,
        OperationType.transferred => AppColors.teal,
        OperationType.repairOpened => AppColors.orange,
        OperationType.repairClosed => AppColors.success,
        OperationType.inventoryChecked => AppColors.blue,
        OperationType.inventoryMissing => AppColors.red,
        OperationType.deleted => AppColors.red,
      };

  IconData get icon => switch (this) {
        OperationType.created => Icons.add_circle_outline,
        OperationType.updated => Icons.edit_outlined,
        OperationType.assigned => Icons.person_outline,
        OperationType.transferred => Icons.swap_horiz,
        OperationType.repairOpened => Icons.build_outlined,
        OperationType.repairClosed => Icons.check_circle_outline,
        OperationType.inventoryChecked => Icons.fact_check_outlined,
        OperationType.inventoryMissing => Icons.warning_amber_outlined,
        OperationType.deleted => Icons.delete_outline,
      };
}

extension RepairStatusX on RepairStatus {
  String get label => switch (this) {
        RepairStatus.open => 'Открыт',
        RepairStatus.inProgress => 'В работе',
        RepairStatus.closed => 'Закрыт',
      };

  Color get color => switch (this) {
        RepairStatus.open => AppColors.red,
        RepairStatus.inProgress => AppColors.orange,
        RepairStatus.closed => AppColors.success,
      };
}

class Equipment {
  Equipment({
    required this.id,
    required this.name,
    required this.inventoryNumber,
    required this.barcode,
    required this.category,
    required this.status,
    required this.condition,
    required this.priority,
    required this.locationKind,
    required this.building,
    required this.room,
    required this.responsible,
    required this.purchaseDate,
    required this.purchasePrice,
    this.nextMaintenance,
    this.warrantyUntil,
    this.notes = '',
    this.imageEmoji = '🖥️',
  });

  final String id;
  final String name;
  final String inventoryNumber;
  final String barcode;
  final String category;
  final EquipmentStatus status;
  final EquipmentCondition condition;
  final EquipmentPriority priority;
  final LocationKind locationKind;
  final String building;
  final String room;
  final String responsible;
  final DateTime purchaseDate;
  final double purchasePrice;
  final DateTime? nextMaintenance;
  final DateTime? warrantyUntil;
  final String notes;
  final String imageEmoji;

  String get locationLabel {
    final kind = locationKind.label;
    if (building.isEmpty && room.isEmpty) return kind;
    if (room.isEmpty) return '$kind · $building';
    return '$kind · $building · $room';
  }

  /// Обратная совместимость со старым полем location.
  String get location => locationLabel;

  Equipment copyWith({
    String? id,
    String? name,
    String? inventoryNumber,
    String? barcode,
    String? category,
    EquipmentStatus? status,
    EquipmentCondition? condition,
    EquipmentPriority? priority,
    LocationKind? locationKind,
    String? building,
    String? room,
    String? responsible,
    DateTime? purchaseDate,
    double? purchasePrice,
    DateTime? nextMaintenance,
    DateTime? warrantyUntil,
    String? notes,
    String? imageEmoji,
  }) {
    return Equipment(
      id: id ?? this.id,
      name: name ?? this.name,
      inventoryNumber: inventoryNumber ?? this.inventoryNumber,
      barcode: barcode ?? this.barcode,
      category: category ?? this.category,
      status: status ?? this.status,
      condition: condition ?? this.condition,
      priority: priority ?? this.priority,
      locationKind: locationKind ?? this.locationKind,
      building: building ?? this.building,
      room: room ?? this.room,
      responsible: responsible ?? this.responsible,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      nextMaintenance: nextMaintenance ?? this.nextMaintenance,
      warrantyUntil: warrantyUntil ?? this.warrantyUntil,
      notes: notes ?? this.notes,
      imageEmoji: imageEmoji ?? this.imageEmoji,
    );
  }
}

class OperationRecord {
  OperationRecord({
    required this.id,
    required this.type,
    required this.equipmentId,
    required this.equipmentName,
    required this.description,
    required this.createdAt,
    this.actor = 'Евгений К.',
  });

  final String id;
  final OperationType type;
  final String equipmentId;
  final String equipmentName;
  final String description;
  final DateTime createdAt;
  final String actor;
}

class RepairTicket {
  RepairTicket({
    required this.id,
    required this.equipmentId,
    required this.equipmentName,
    required this.title,
    required this.description,
    required this.status,
    required this.createdAt,
    this.closedAt,
  });

  final String id;
  final String equipmentId;
  final String equipmentName;
  final String title;
  final String description;
  final RepairStatus status;
  final DateTime createdAt;
  final DateTime? closedAt;
}

class TransferRecord {
  TransferRecord({
    required this.id,
    required this.equipmentId,
    required this.equipmentName,
    required this.fromLabel,
    required this.toLabel,
    required this.createdAt,
    this.comment = '',
  });

  final String id;
  final String equipmentId;
  final String equipmentName;
  final String fromLabel;
  final String toLabel;
  final DateTime createdAt;
  final String comment;
}

class InventoryCheck {
  InventoryCheck({
    required this.equipmentId,
    required this.found,
    this.checkedAt,
  });

  final String equipmentId;
  final bool found;
  final DateTime? checkedAt;
}

class EquipmentCategoryGoal {
  const EquipmentCategoryGoal({
    required this.title,
    required this.subtitle,
    required this.progress,
    required this.color,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final double progress;
  final Color color;
  final IconData icon;
}

class MaintenanceEvent {
  const MaintenanceEvent({
    required this.id,
    required this.title,
    required this.equipmentName,
    required this.date,
    required this.timeLabel,
    required this.type,
    required this.color,
    this.equipmentId,
  });

  final String id;
  final String title;
  final String equipmentName;
  final DateTime date;
  final String timeLabel;
  final String type;
  final Color color;
  final String? equipmentId;
}
