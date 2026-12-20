import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../api/equipment_api.dart';
import '../models/equipment.dart';

/// Локальное хранилище учёта (данные сохраняются между запусками).
class LocalStorage {
  static const _itemsKey = 'equipment_items_v1';
  static const _historyKey = 'operation_history_v1';
  static const _repairsKey = 'repairs_v1';
  static const _transfersKey = 'transfers_v1';
  static const _seededKey = 'catalog_seeded_v1';

  Future<bool> get isSeeded async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_seededKey) ?? false;
  }

  Future<void> markSeeded() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_seededKey, true);
  }

  Future<List<Equipment>?> loadItems() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_itemsKey);
    if (raw == null) return null;
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => EquipmentJson.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveItems(List<Equipment> items) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      items
          .map(
            (e) => {
              ...EquipmentJson.toJson(e),
              'id': e.id,
            },
          )
          .toList(),
    );
    await prefs.setString(_itemsKey, encoded);
  }

  Future<List<OperationRecord>> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_historyKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) {
      final m = e as Map<String, dynamic>;
      return OperationRecord(
        id: m['id'] as String,
        type: OperationType.values.firstWhere(
          (t) => t.name == m['type'],
          orElse: () => OperationType.updated,
        ),
        equipmentId: m['equipmentId'] as String,
        equipmentName: m['equipmentName'] as String,
        description: m['description'] as String,
        createdAt: DateTime.parse(m['createdAt'] as String),
        actor: m['actor'] as String? ?? 'Евгений К.',
      );
    }).toList();
  }

  Future<void> saveHistory(List<OperationRecord> history) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _historyKey,
      jsonEncode(
        history
            .map(
              (h) => {
                'id': h.id,
                'type': h.type.name,
                'equipmentId': h.equipmentId,
                'equipmentName': h.equipmentName,
                'description': h.description,
                'createdAt': h.createdAt.toIso8601String(),
                'actor': h.actor,
              },
            )
            .toList(),
      ),
    );
  }

  Future<List<RepairTicket>> loadRepairs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_repairsKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) {
      final m = e as Map<String, dynamic>;
      return RepairTicket(
        id: m['id'] as String,
        equipmentId: m['equipmentId'] as String,
        equipmentName: m['equipmentName'] as String,
        title: m['title'] as String,
        description: m['description'] as String,
        status: RepairStatus.values.firstWhere(
          (s) => s.name == m['status'],
          orElse: () => RepairStatus.open,
        ),
        createdAt: DateTime.parse(m['createdAt'] as String),
        closedAt: m['closedAt'] != null
            ? DateTime.parse(m['closedAt'] as String)
            : null,
      );
    }).toList();
  }

  Future<void> saveRepairs(List<RepairTicket> repairs) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _repairsKey,
      jsonEncode(
        repairs
            .map(
              (r) => {
                'id': r.id,
                'equipmentId': r.equipmentId,
                'equipmentName': r.equipmentName,
                'title': r.title,
                'description': r.description,
                'status': r.status.name,
                'createdAt': r.createdAt.toIso8601String(),
                'closedAt': r.closedAt?.toIso8601String(),
              },
            )
            .toList(),
      ),
    );
  }

  Future<List<TransferRecord>> loadTransfers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_transfersKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) {
      final m = e as Map<String, dynamic>;
      return TransferRecord(
        id: m['id'] as String,
        equipmentId: m['equipmentId'] as String,
        equipmentName: m['equipmentName'] as String,
        fromLabel: m['fromLabel'] as String,
        toLabel: m['toLabel'] as String,
        createdAt: DateTime.parse(m['createdAt'] as String),
        comment: m['comment'] as String? ?? '',
      );
    }).toList();
  }

  Future<void> saveTransfers(List<TransferRecord> transfers) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _transfersKey,
      jsonEncode(
        transfers
            .map(
              (t) => {
                'id': t.id,
                'equipmentId': t.equipmentId,
                'equipmentName': t.equipmentName,
                'fromLabel': t.fromLabel,
                'toLabel': t.toLabel,
                'createdAt': t.createdAt.toIso8601String(),
                'comment': t.comment,
              },
            )
            .toList(),
      ),
    );
  }
}
