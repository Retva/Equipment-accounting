import 'package:equipment_accounting/api/equipment_api.dart';
import 'package:equipment_accounting/models/equipment.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Equipment JSON round-trip fields for API contract', () {
    final item = Equipment(
      id: 'temp',
      name: 'Test Device',
      inventoryNumber: 'EQ-T-1',
      barcode: '4600000000001',
      category: 'Ноутбуки',
      status: EquipmentStatus.active,
      condition: EquipmentCondition.good,
      priority: EquipmentPriority.high,
      locationKind: LocationKind.office,
      building: 'Корпус А',
      room: 'Каб. 101',
      responsible: 'Тест',
      purchaseDate: DateTime(2024, 5, 1),
      purchasePrice: 10000,
      notes: 'note',
      imageEmoji: '💻',
    );

    final json = EquipmentJson.toJson(item);
    expect(json['inventory_number'], 'EQ-T-1');
    expect(json['barcode'], '4600000000001');
    expect(json['purchase_price'], 10000);
    expect(json['status'], 'active');
    expect(json['building'], 'Корпус А');

    final parsed = EquipmentJson.fromJson({
      ...json,
      'id': '11111111-1111-1111-1111-111111111111',
      'purchase_price': 10000,
    });
    expect(parsed.name, 'Test Device');
    expect(parsed.status, EquipmentStatus.active);
    expect(parsed.inventoryNumber, 'EQ-T-1');
    expect(parsed.barcode, '4600000000001');
  });
}
