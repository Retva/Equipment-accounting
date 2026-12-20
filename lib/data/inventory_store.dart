import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../api/equipment_api.dart';
import '../models/equipment.dart';
import 'local_storage.dart';
import 'mock_data.dart';

enum DataSourceMode { remote, offline }

class InventoryStore extends ChangeNotifier {
  InventoryStore({EquipmentApi? api, LocalStorage? storage})
      : _api = api ?? EquipmentApi(),
        _storage = storage ?? LocalStorage();

  final EquipmentApi _api;
  final LocalStorage _storage;
  final _uuid = const Uuid();

  List<Equipment> _items = [];
  final List<OperationRecord> _history = [];
  final List<RepairTicket> _repairs = [];
  final List<TransferRecord> _transfers = [];
  final Map<String, InventoryCheck> _inventoryChecks = {};

  String _searchQuery = '';
  EquipmentStatus? _statusFilter;
  DataSourceMode _mode = DataSourceMode.offline;
  bool _loading = true;
  String? _error;
  bool _inventorySessionActive = false;

  List<Equipment> get items => List.unmodifiable(_items);
  List<OperationRecord> get history => List.unmodifiable(
        _history.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
      );
  List<RepairTicket> get repairs => List.unmodifiable(_repairs);
  List<RepairTicket> get openRepairs =>
      _repairs.where((r) => r.status != RepairStatus.closed).toList();
  List<TransferRecord> get transfers => List.unmodifiable(
        _transfers.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
      );
  String get searchQuery => _searchQuery;
  EquipmentStatus? get statusFilter => _statusFilter;
  DataSourceMode get mode => _mode;
  bool get loading => _loading;
  String? get error => _error;
  bool get isRemote => _mode == DataSourceMode.remote;
  bool get inventorySessionActive => _inventorySessionActive;

  int get inventoryCheckedCount =>
      _inventoryChecks.values.where((c) => c.checkedAt != null).length;
  int get inventoryFoundCount =>
      _inventoryChecks.values.where((c) => c.found).length;
  int get inventoryMissingCount => _inventoryChecks.values
      .where((c) => c.checkedAt != null && !c.found)
      .length;

  List<Equipment> get filteredItems {
    final q = _searchQuery.trim().toLowerCase();
    return _items.where((item) {
      final matchesSearch = q.isEmpty ||
          item.name.toLowerCase().contains(q) ||
          item.inventoryNumber.toLowerCase().contains(q) ||
          item.barcode.toLowerCase().contains(q) ||
          item.responsible.toLowerCase().contains(q) ||
          item.locationLabel.toLowerCase().contains(q);
      final matchesStatus =
          _statusFilter == null || item.status == _statusFilter;
      return matchesSearch && matchesStatus;
    }).toList();
  }

  int get totalCount => _items.length;
  int get activeCount =>
      _items.where((e) => e.status == EquipmentStatus.active).length;
  int get repairCount =>
      _items.where((e) => e.status == EquipmentStatus.inRepair).length;
  int get inspectedToday =>
      _inventorySessionActive ? inventoryCheckedCount : 5;
  int get inspectTarget => _inventorySessionActive ? _items.length : 8;
  double get totalValue =>
      _items.fold(0, (sum, e) => sum + e.purchasePrice);

  Map<EquipmentCondition, int> get conditionDistribution {
    final map = <EquipmentCondition, int>{
      for (final c in EquipmentCondition.values) c: 0,
    };
    for (final item in _items) {
      map[item.condition] = (map[item.condition] ?? 0) + 1;
    }
    return map;
  }

  Map<EquipmentPriority, List<Equipment>> get byPriority {
    final map = <EquipmentPriority, List<Equipment>>{
      for (final p in EquipmentPriority.values) p: [],
    };
    for (final item in filteredItems) {
      map[item.priority]!.add(item);
    }
    return map;
  }

  List<Equipment> get urgentItems {
    return _items
        .where(
          (e) =>
              e.priority == EquipmentPriority.high ||
              e.status == EquipmentStatus.inRepair ||
              e.status == EquipmentStatus.missing ||
              (e.warrantyUntil != null &&
                  e.warrantyUntil!.isBefore(
                    DateTime.now().add(const Duration(days: 60)),
                  )),
        )
        .toList();
  }

  InventoryCheck? inventoryCheckFor(String id) => _inventoryChecks[id];

  Future<void> initialize() async {
    _loading = true;
    _error = null;
    notifyListeners();

    // 1) Пытаемся подключить backend (для ПК/сети).
    final healthy = await _api.isHealthy();
    if (healthy) {
      try {
        _items = await _api.fetchEquipment();
        _mode = DataSourceMode.remote;
        await _loadOrSeedExtras(forceSeedIfEmpty: true);
        _loading = false;
        notifyListeners();
        return;
      } catch (e) {
        _error = e.toString();
      }
    }

    // 2) Офлайн: локальные сохранённые данные или стартовый набор.
    _mode = DataSourceMode.offline;
    final saved = await _storage.loadItems();
    if (saved != null && saved.isNotEmpty) {
      _items = saved;
      _history
        ..clear()
        ..addAll(await _storage.loadHistory());
      _repairs
        ..clear()
        ..addAll(await _storage.loadRepairs());
      _transfers
        ..clear()
        ..addAll(await _storage.loadTransfers());
    } else {
      _items = List<Equipment>.from(MockData.equipment);
      _seedExtras();
      await _persistAll();
      await _storage.markSeeded();
    }

    _loading = false;
    notifyListeners();
  }

  Future<void> _loadOrSeedExtras({required bool forceSeedIfEmpty}) async {
    final history = await _storage.loadHistory();
    final repairs = await _storage.loadRepairs();
    final transfers = await _storage.loadTransfers();
    if (history.isNotEmpty || repairs.isNotEmpty || transfers.isNotEmpty) {
      _history
        ..clear()
        ..addAll(history);
      _repairs
        ..clear()
        ..addAll(repairs);
      _transfers
        ..clear()
        ..addAll(transfers);
      return;
    }
    if (forceSeedIfEmpty) {
      _seedExtras();
      await _persistExtras();
    }
  }

  void _seedExtras() {
    if (_history.isNotEmpty) return;
    final now = DateTime.now();
    _history.addAll([
      OperationRecord(
        id: _uuid.v4(),
        type: OperationType.created,
        equipmentId: '1',
        equipmentName: 'MacBook Pro 16"',
        description: 'Постановка на учёт',
        createdAt: now.subtract(const Duration(days: 40)),
        actor: 'Евгений К.',
      ),
      OperationRecord(
        id: _uuid.v4(),
        type: OperationType.transferred,
        equipmentId: '5',
        equipmentName: 'Lenovo ThinkPad X1',
        description: 'Корпус А · Каб. 201 → Корпус А · Каб. 210',
        createdAt: now.subtract(const Duration(days: 12)),
        actor: 'Евгений К.',
      ),
      OperationRecord(
        id: _uuid.v4(),
        type: OperationType.repairOpened,
        equipmentId: '3',
        equipmentName: 'Canon imageRUNNER',
        description: 'Замена термоузла',
        createdAt: now.subtract(const Duration(days: 5)),
        actor: 'Евгений К.',
      ),
      OperationRecord(
        id: _uuid.v4(),
        type: OperationType.assigned,
        equipmentId: '8',
        equipmentName: 'Samsung Galaxy Tab S9',
        description: 'Закреплено за: Дмитрий П.',
        createdAt: now.subtract(const Duration(days: 2)),
        actor: 'Евгений К.',
      ),
    ]);
    _repairs.add(
      RepairTicket(
        id: _uuid.v4(),
        equipmentId: '3',
        equipmentName: 'Canon imageRUNNER',
        title: 'Замена термоузла',
        description: 'Ошибка нагрева, требуется замена узла',
        status: RepairStatus.inProgress,
        createdAt: now.subtract(const Duration(days: 5)),
      ),
    );
    _transfers.add(
      TransferRecord(
        id: _uuid.v4(),
        equipmentId: '5',
        equipmentName: 'Lenovo ThinkPad X1',
        fromLabel: 'Корпус А · Каб. 201',
        toLabel: 'Корпус А · Каб. 210',
        createdAt: now.subtract(const Duration(days: 12)),
        comment: 'Смена рабочего места',
      ),
    );
  }

  Future<void> _persistAll() async {
    await _storage.saveItems(_items);
    await _persistExtras();
  }

  Future<void> _persistExtras() async {
    await _storage.saveHistory(_history);
    await _storage.saveRepairs(_repairs);
    await _storage.saveTransfers(_transfers);
  }

  void _log(OperationType type, Equipment item, String description) {
    _history.insert(
      0,
      OperationRecord(
        id: _uuid.v4(),
        type: type,
        equipmentId: item.id,
        equipmentName: item.name,
        description: description,
        createdAt: DateTime.now(),
        actor: 'Евгений К.',
      ),
    );
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setStatusFilter(EquipmentStatus? status) {
    _statusFilter = status;
    notifyListeners();
  }

  Future<void> addEquipment(Equipment equipment) async {
    late Equipment saved;
    if (_mode == DataSourceMode.remote) {
      saved = await _api.createEquipment(equipment);
    } else {
      saved = equipment.copyWith(
        id: _uuid.v4(),
        barcode: equipment.barcode.isEmpty
            ? '46${DateTime.now().millisecondsSinceEpoch % 10000000000}'
            : equipment.barcode,
      );
    }
    _items = [saved, ..._items];
    _log(
      OperationType.created,
      saved,
      'Добавлено в учёт · ${saved.inventoryNumber}',
    );
    await _persistAll();
    notifyListeners();
  }

  Future<void> updateEquipment(
    Equipment equipment, {
    bool logChange = true,
  }) async {
    if (_mode == DataSourceMode.remote) {
      await _api.updateEquipment(equipment);
    }
    final index = _items.indexWhere((e) => e.id == equipment.id);
    if (index == -1) return;
    _items = [..._items]..[index] = equipment;
    if (logChange) {
      _log(OperationType.updated, equipment, 'Карточка обновлена');
    }
    await _persistAll();
    notifyListeners();
  }

  Future<void> assignEmployee(String equipmentId, String employee) async {
    final item = findById(equipmentId);
    if (item == null) return;
    final updated = item.copyWith(responsible: employee);
    await updateEquipment(updated, logChange: false);
    _log(OperationType.assigned, updated, 'Закреплено за: $employee');
    await _persistExtras();
    notifyListeners();
  }

  Future<void> transferEquipment({
    required String equipmentId,
    required LocationKind locationKind,
    required String building,
    required String room,
    String comment = '',
  }) async {
    final item = findById(equipmentId);
    if (item == null) return;
    final from = item.locationLabel;
    final updated = item.copyWith(
      locationKind: locationKind,
      building: building,
      room: room,
    );
    final to = updated.locationLabel;
    await updateEquipment(updated, logChange: false);
    _transfers.insert(
      0,
      TransferRecord(
        id: _uuid.v4(),
        equipmentId: updated.id,
        equipmentName: updated.name,
        fromLabel: from,
        toLabel: to,
        createdAt: DateTime.now(),
        comment: comment,
      ),
    );
    _log(
      OperationType.transferred,
      updated,
      '$from → $to${comment.isEmpty ? '' : ' · $comment'}',
    );
    await _persistExtras();
    notifyListeners();
  }

  Future<void> openRepair({
    required String equipmentId,
    required String title,
    required String description,
  }) async {
    final item = findById(equipmentId);
    if (item == null) return;
    final ticket = RepairTicket(
      id: _uuid.v4(),
      equipmentId: item.id,
      equipmentName: item.name,
      title: title,
      description: description,
      status: RepairStatus.open,
      createdAt: DateTime.now(),
    );
    _repairs.insert(0, ticket);
    final updated = item.copyWith(
      status: EquipmentStatus.inRepair,
      condition: EquipmentCondition.broken,
      notes: description,
    );
    await updateEquipment(updated, logChange: false);
    _log(OperationType.repairOpened, updated, title);
    await _persistExtras();
    notifyListeners();
  }

  Future<void> closeRepair(String repairId) async {
    final index = _repairs.indexWhere((r) => r.id == repairId);
    if (index == -1) return;
    final ticket = _repairs[index];
    _repairs[index] = RepairTicket(
      id: ticket.id,
      equipmentId: ticket.equipmentId,
      equipmentName: ticket.equipmentName,
      title: ticket.title,
      description: ticket.description,
      status: RepairStatus.closed,
      createdAt: ticket.createdAt,
      closedAt: DateTime.now(),
    );
    final item = findById(ticket.equipmentId);
    if (item != null) {
      final updated = item.copyWith(
        status: EquipmentStatus.active,
        condition: EquipmentCondition.good,
      );
      await updateEquipment(updated, logChange: false);
      _log(
        OperationType.repairClosed,
        updated,
        'Закрыт ремонт: ${ticket.title}',
      );
    }
    await _persistExtras();
    notifyListeners();
  }

  void startInventorySession() {
    _inventorySessionActive = true;
    _inventoryChecks
      ..clear()
      ..addEntries(
        _items.map(
          (e) => MapEntry(
            e.id,
            InventoryCheck(equipmentId: e.id, found: false),
          ),
        ),
      );
    notifyListeners();
  }

  Future<void> markInventoryFound(
    String equipmentId, {
    required bool found,
  }) async {
    if (!_inventorySessionActive) return;
    final item = findById(equipmentId);
    _inventoryChecks[equipmentId] = InventoryCheck(
      equipmentId: equipmentId,
      found: found,
      checkedAt: DateTime.now(),
    );
    if (item != null) {
      _log(
        found ? OperationType.inventoryChecked : OperationType.inventoryMissing,
        item,
        found
            ? 'Подтверждено при инвентаризации'
            : 'Не найдено при инвентаризации',
      );
      if (!found && item.status != EquipmentStatus.missing) {
        final idx = _items.indexWhere((e) => e.id == equipmentId);
        if (idx != -1) {
          _items = [..._items]
            ..[idx] = item.copyWith(status: EquipmentStatus.missing);
        }
      }
      await _persistAll();
    }
    notifyListeners();
  }

  Future<void> finishInventorySession() async {
    _inventorySessionActive = false;
    await _persistExtras();
    notifyListeners();
  }

  Future<void> removeEquipment(String id) async {
    final item = findById(id);
    if (_mode == DataSourceMode.remote) {
      await _api.deleteEquipment(id);
    }
    if (item != null) {
      _log(OperationType.deleted, item, 'Удалено из учёта');
    }
    _items = _items.where((e) => e.id != id).toList();
    await _persistAll();
    notifyListeners();
  }

  Equipment? findById(String id) {
    try {
      return _items.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  String buildReport({required String type, String? author}) {
    final buf = StringBuffer();
    final now = DateTime.now();
    buf.writeln('Отчёт: $type');
    buf.writeln(
      'Дата: ${now.day.toString().padLeft(2, '0')}.'
      '${now.month.toString().padLeft(2, '0')}.${now.year}',
    );
    buf.writeln(
      'Источник: ${isRemote ? 'сервер' : 'локальная база на устройстве'}',
    );
    if (author != null && author.trim().isNotEmpty) {
      buf.writeln('Автор: ${author.trim()}');
    }
    buf.writeln('');

    switch (type) {
      case 'Полный реестр':
        buf.writeln('Всего единиц: $totalCount');
        buf.writeln('Стоимость парка: ${totalValue.toStringAsFixed(0)} ₽');
        buf.writeln('');
        for (final e in _items) {
          buf.writeln(
            '• ${e.inventoryNumber} | ${e.name} | ${e.status.label} | '
            '${e.locationLabel} | ${e.responsible} | ${e.barcode}',
          );
        }
      case 'По состоянию':
        for (final entry in conditionDistribution.entries) {
          buf.writeln('${entry.key.label}: ${entry.value}');
        }
      case 'Ремонты':
        buf.writeln('Открытых заявок: ${openRepairs.length}');
        for (final r in _repairs) {
          buf.writeln('• [${r.status.label}] ${r.equipmentName}: ${r.title}');
        }
      case 'Перемещения':
        for (final t in transfers) {
          buf.writeln('• ${t.equipmentName}: ${t.fromLabel} → ${t.toLabel}');
        }
      case 'Инвентаризация':
        buf.writeln('Проверено: $inventoryCheckedCount / $totalCount');
        buf.writeln('Найдено: $inventoryFoundCount');
        buf.writeln('Не найдено: $inventoryMissingCount');
      default:
        buf.writeln('Неизвестный тип отчёта');
    }
    return buf.toString();
  }
}
