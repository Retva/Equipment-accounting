import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/equipment.dart';

class EquipmentApi {
  EquipmentApi({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final http.Client _client;
  final String _baseUrl;

  Uri _uri(String path, [Map<String, String>? query]) {
    return Uri.parse('$_baseUrl$path').replace(queryParameters: query);
  }

  Future<bool> isHealthy() async {
    try {
      final response =
          await _client.get(_uri('/health')).timeout(ApiConfig.timeout);
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<List<Equipment>> fetchEquipment({String? query}) async {
    final response = await _client
        .get(
          _uri('/api/v1/equipment', {
            if (query != null && query.isNotEmpty) 'q': query,
          }),
        )
        .timeout(ApiConfig.timeout);
    _ensureOk(response);
    final list = jsonDecode(response.body) as List<dynamic>;
    return list
        .map((e) => EquipmentJson.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Equipment> createEquipment(Equipment item) async {
    final response = await _client
        .post(
          _uri('/api/v1/equipment'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(EquipmentJson.toJson(item)),
        )
        .timeout(ApiConfig.timeout);
    _ensureOk(response, successCodes: {200, 201});
    return EquipmentJson.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<Equipment> updateEquipment(Equipment item) async {
    final response = await _client
        .put(
          _uri('/api/v1/equipment/${item.id}'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(EquipmentJson.toJson(item)),
        )
        .timeout(ApiConfig.timeout);
    _ensureOk(response);
    return EquipmentJson.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<void> deleteEquipment(String id) async {
    final response = await _client
        .delete(_uri('/api/v1/equipment/$id'))
        .timeout(ApiConfig.timeout);
    _ensureOk(response, successCodes: {200, 204});
  }

  void _ensureOk(http.Response response, {Set<int> successCodes = const {200}}) {
    if (!successCodes.contains(response.statusCode)) {
      throw EquipmentApiException(
        'HTTP ${response.statusCode}: ${response.body}',
      );
    }
  }
}

class EquipmentApiException implements Exception {
  EquipmentApiException(this.message);
  final String message;

  @override
  String toString() => 'EquipmentApiException: $message';
}

extension EquipmentJson on Equipment {
  static Equipment fromJson(Map<String, dynamic> json) {
    final legacyLocation = json['location'] as String?;
    return Equipment(
      id: json['id'].toString(),
      name: json['name'] as String,
      inventoryNumber: json['inventory_number'] as String,
      barcode: json['barcode'] as String? ?? '',
      category: json['category'] as String,
      status: _statusFrom(json['status'] as String),
      condition: _conditionFrom(json['condition'] as String),
      priority: _priorityFrom(json['priority'] as String),
      locationKind: _kindFrom(json['location_kind'] as String?),
      building: json['building'] as String? ??
          _splitLocation(legacyLocation).$1,
      room: json['room'] as String? ?? _splitLocation(legacyLocation).$2,
      responsible: json['responsible'] as String,
      purchaseDate: DateTime.parse(json['purchase_date'] as String),
      purchasePrice: (json['purchase_price'] as num).toDouble(),
      nextMaintenance: json['next_maintenance'] != null
          ? DateTime.parse(json['next_maintenance'] as String)
          : null,
      warrantyUntil: json['warranty_until'] != null
          ? DateTime.parse(json['warranty_until'] as String)
          : null,
      notes: json['notes'] as String? ?? '',
      imageEmoji: json['image_emoji'] as String? ?? '🖥️',
    );
  }

  static Map<String, dynamic> toJson(Equipment item) {
    String d(DateTime value) =>
        '${value.year.toString().padLeft(4, '0')}-'
        '${value.month.toString().padLeft(2, '0')}-'
        '${value.day.toString().padLeft(2, '0')}';

    return {
      'name': item.name,
      'inventory_number': item.inventoryNumber,
      'barcode': item.barcode,
      'category': item.category,
      'status': item.status.name,
      'condition': item.condition.name,
      'priority': item.priority.name,
      'location_kind': item.locationKind.name,
      'building': item.building,
      'room': item.room,
      'location': item.locationLabel,
      'responsible': item.responsible,
      'purchase_date': d(item.purchaseDate),
      'purchase_price': item.purchasePrice,
      'next_maintenance':
          item.nextMaintenance != null ? d(item.nextMaintenance!) : null,
      'warranty_until':
          item.warrantyUntil != null ? d(item.warrantyUntil!) : null,
      'notes': item.notes,
      'image_emoji': item.imageEmoji,
    };
  }

  static (String, String) _splitLocation(String? location) {
    if (location == null || location.isEmpty) return ('', '');
    final parts = location.split('·').map((e) => e.trim()).toList();
    if (parts.length >= 2) return (parts[0], parts[1]);
    return (location, '');
  }

  static EquipmentStatus _statusFrom(String value) =>
      EquipmentStatus.values.firstWhere(
        (e) => e.name == value,
        orElse: () => EquipmentStatus.active,
      );

  static EquipmentCondition _conditionFrom(String value) =>
      EquipmentCondition.values.firstWhere(
        (e) => e.name == value,
        orElse: () => EquipmentCondition.good,
      );

  static EquipmentPriority _priorityFrom(String value) =>
      EquipmentPriority.values.firstWhere(
        (e) => e.name == value,
        orElse: () => EquipmentPriority.medium,
      );

  static LocationKind _kindFrom(String? value) => LocationKind.values.firstWhere(
        (e) => e.name == value,
        orElse: () => LocationKind.office,
      );
}
