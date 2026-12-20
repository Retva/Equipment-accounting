import 'package:equipment_accounting/data/inventory_store.dart';
import 'package:equipment_accounting/models/equipment.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Offline initialize loads mock data', () async {
    final store = InventoryStore();
    await store.initialize();

    expect(store.mode, DataSourceMode.offline);
    expect(store.totalCount, greaterThan(0));
    expect(store.loading, isFalse);
  });

  test('Search by name, inventory and barcode', () async {
    final store = InventoryStore();
    await store.initialize();

    store.setSearchQuery('MacBook');
    expect(store.filteredItems, isNotEmpty);

    store.setSearchQuery('EQ-2024-001');
    expect(store.filteredItems.first.inventoryNumber, 'EQ-2024-001');

    store.setSearchQuery('4601234567890');
    expect(store.filteredItems.first.barcode, '4601234567890');
  });

  test('Transfer and history are recorded', () async {
    final store = InventoryStore();
    await store.initialize();
    final item = store.items.first;

    await store.transferEquipment(
      equipmentId: item.id,
      locationKind: LocationKind.office,
      building: 'Корпус Б',
      room: 'Каб. 105',
      comment: 'Тест',
    );

    expect(store.transfers.first.toLabel.contains('Каб. 105'), isTrue);
    expect(
      store.history.any((h) => h.type == OperationType.transferred),
      isTrue,
    );
  });

  test('Local persistence restores equipment after re-init', () async {
    final first = InventoryStore();
    await first.initialize();
    final before = first.totalCount;
    await first.addEquipment(
      Equipment(
        id: 'temp',
        name: 'Persist Device',
        inventoryNumber: 'EQ-PERS-1',
        barcode: '4601111222333',
        category: 'Периферия',
        status: EquipmentStatus.active,
        condition: EquipmentCondition.newItem,
        priority: EquipmentPriority.low,
        locationKind: LocationKind.office,
        building: 'Корпус А',
        room: 'Каб. 105',
        responsible: 'Евгений К.',
        purchaseDate: DateTime(2026, 1, 1),
        purchasePrice: 1000,
      ),
    );

    final second = InventoryStore();
    await second.initialize();
    expect(second.totalCount, before + 1);
    expect(
      second.items.any((e) => e.inventoryNumber == 'EQ-PERS-1'),
      isTrue,
    );
  });
}
