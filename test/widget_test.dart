import 'dart:ui';

import 'package:equipment_accounting/data/auth_store.dart';
import 'package:equipment_accounting/data/inventory_store.dart';
import 'package:equipment_accounting/data/settings_store.dart';
import 'package:equipment_accounting/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('ru');
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('App boots with overview after login', (tester) async {
    final view = tester.view;
    view.physicalSize = const Size(1080, 2400);
    view.devicePixelRatio = 3;
    addTearDown(view.resetPhysicalSize);
    addTearDown(view.resetDevicePixelRatio);

    final store = InventoryStore();
    await store.initialize();
    final settings = SettingsStore();
    await settings.load();
    final auth = AuthStore();
    await auth.load();
    await auth.register(
      login: 'evgeniy',
      password: '1234',
      fullName: 'Костин Евгений',
      role: 'Кладовщик',
    );

    await tester.pumpWidget(
      EquipmentAccountingApp(store: store, settings: settings, auth: auth),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Привет'), findsOneWidget);
    expect(find.textContaining('Евгений'), findsOneWidget);
  });

  testWidgets('Shows login when session is empty', (tester) async {
    final view = tester.view;
    view.physicalSize = const Size(1080, 2400);
    view.devicePixelRatio = 3;
    addTearDown(view.resetPhysicalSize);
    addTearDown(view.resetDevicePixelRatio);

    final store = InventoryStore();
    await store.initialize();
    final settings = SettingsStore();
    await settings.load();
    final auth = AuthStore();
    await auth.load();

    await tester.pumpWidget(
      EquipmentAccountingApp(store: store, settings: settings, auth: auth),
    );
    await tester.pumpAndSettle();
    expect(find.text('Войти'), findsOneWidget);
  });
}
