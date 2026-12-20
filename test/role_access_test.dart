import 'package:equipment_accounting/data/role_access.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Кладовщик can inventory but not reports', () {
    final access = RoleAccess.forRole('Кладовщик');
    expect(access.canInventory, isTrue);
    expect(access.canTransfers, isTrue);
    expect(access.canRepairs, isFalse);
    expect(access.canViewReports, isFalse);
  });

  test('Бухгалтер sees reports but not operations mutations', () {
    final access = RoleAccess.forRole('Бухгалтер');
    expect(access.canViewReports, isTrue);
    expect(access.canExportReports, isTrue);
    expect(access.canInventory, isFalse);
    expect(access.canManageEquipment, isFalse);
  });

  test('Аудитор is read-only on equipment', () {
    final access = RoleAccess.forRole('Аудитор');
    expect(access.canViewEquipment, isTrue);
    expect(access.canManageEquipment, isFalse);
    expect(access.canRepairs, isFalse);
    expect(access.canExportReports, isTrue);
  });

  test('Администратор has full access', () {
    final access = RoleAccess.forRole('Системный администратор');
    expect(access.canManageEquipment, isTrue);
    expect(access.canInventory, isTrue);
    expect(access.canRepairs, isTrue);
    expect(access.canViewReports, isTrue);
  });
}
