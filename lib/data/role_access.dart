/// Права доступа по должностям.
enum AppPermission {
  viewHome,
  viewEquipment,
  manageEquipment,
  viewOperations,
  inventory,
  transfers,
  repairs,
  viewReports,
  exportReports,
}

class RoleAccess {
  RoleAccess._(this.role, this._permissions);

  final String role;
  final Set<AppPermission> _permissions;

  bool can(AppPermission permission) => _permissions.contains(permission);

  bool get canViewHome => can(AppPermission.viewHome);
  bool get canViewEquipment => can(AppPermission.viewEquipment);
  bool get canManageEquipment => can(AppPermission.manageEquipment);
  bool get canViewOperations => can(AppPermission.viewOperations);
  bool get canInventory => can(AppPermission.inventory);
  bool get canTransfers => can(AppPermission.transfers);
  bool get canRepairs => can(AppPermission.repairs);
  bool get canViewReports => can(AppPermission.viewReports);
  bool get canExportReports => can(AppPermission.exportReports);

  /// Краткое описание для экрана профиля.
  List<String> get descriptions {
    final items = <String>[];
    if (canViewEquipment) {
      items.add(
        canManageEquipment
            ? 'Каталог техники: просмотр и изменение'
            : 'Каталог техники: только просмотр',
      );
    }
    if (canInventory) items.add('Инвентаризация');
    if (canTransfers) items.add('Перемещения');
    if (canRepairs) items.add('Ремонты');
    if (canViewReports) {
      items.add(
        canExportReports
            ? 'Отчёты и экспорт документов'
            : 'Просмотр отчётов',
      );
    }
    if (items.isEmpty) items.add('Базовый доступ к профилю');
    return items;
  }

  static RoleAccess forRole(String? role) {
    final normalized = role?.trim() ?? '';
    return RoleAccess._(normalized, _matrix[normalized] ?? _auditor);
  }

  static const _all = {
    AppPermission.viewHome,
    AppPermission.viewEquipment,
    AppPermission.manageEquipment,
    AppPermission.viewOperations,
    AppPermission.inventory,
    AppPermission.transfers,
    AppPermission.repairs,
    AppPermission.viewReports,
    AppPermission.exportReports,
  };

  static const _auditor = {
    AppPermission.viewHome,
    AppPermission.viewEquipment,
    AppPermission.viewOperations,
    AppPermission.viewReports,
    AppPermission.exportReports,
  };

  static const Map<String, Set<AppPermission>> _matrix = {
    'Кладовщик': {
      AppPermission.viewHome,
      AppPermission.viewEquipment,
      AppPermission.manageEquipment,
      AppPermission.viewOperations,
      AppPermission.inventory,
      AppPermission.transfers,
    },
    'Инженер': {
      AppPermission.viewHome,
      AppPermission.viewEquipment,
      AppPermission.viewOperations,
      AppPermission.repairs,
      AppPermission.transfers,
    },
    'Системный администратор': _all,
    'Руководитель ИТ': _all,
    'Бухгалтер': {
      AppPermission.viewHome,
      AppPermission.viewEquipment,
      AppPermission.viewReports,
      AppPermission.exportReports,
    },
    'Аудитор': _auditor,
    'Специалист по закупкам': {
      AppPermission.viewHome,
      AppPermission.viewEquipment,
      AppPermission.manageEquipment,
      AppPermission.viewReports,
      AppPermission.exportReports,
    },
  };
}
