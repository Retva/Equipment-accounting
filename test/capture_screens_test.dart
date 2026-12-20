import 'dart:io';
import 'dart:ui' as ui;

import 'package:equipment_accounting/data/auth_store.dart';
import 'package:equipment_accounting/data/inventory_store.dart';
import 'package:equipment_accounting/data/settings_store.dart';
import 'package:equipment_accounting/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _loadFileFont(String family, String path) async {
  final bytes = await File(path).readAsBytes();
  final data = ByteData.sublistView(bytes);
  final loader = FontLoader(family)..addFont(Future.value(data));
  await loader.load();
}

Future<void> _loadFonts() async {
  const flutter = r'C:\Users\user1\flutter\bin\cache\artifacts\material_fonts';
  const phosphor =
      r'C:\Users\user1\AppData\Local\Pub\Cache\hosted\pub.dev\phosphor_flutter-2.1.0\lib\fonts';
  await _loadFileFont('Roboto', '$flutter\\Roboto-Regular.ttf');
  await _loadFileFont('Roboto', '$flutter\\Roboto-Medium.ttf');
  await _loadFileFont('Roboto', '$flutter\\Roboto-Bold.ttf');
  const prefix = 'packages/phosphor_flutter/Phosphor';
  await _loadFileFont('${prefix}Regular', '$phosphor\\Phosphor.ttf');
  await _loadFileFont('${prefix}Bold', '$phosphor\\Phosphor-Bold.ttf');
  await _loadFileFont('${prefix}Fill', '$phosphor\\Phosphor-Fill.ttf');
  await _loadFileFont('${prefix}Light', '$phosphor\\Phosphor-Light.ttf');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('ru');
    SharedPreferences.setMockInitialValues({});
    await _loadFonts();
  });

  testWidgets('capture app screens', (tester) async {
    final view = tester.view;
    view.physicalSize = const Size(1170, 2532);
    view.devicePixelRatio = 3;
    addTearDown(view.resetPhysicalSize);
    addTearDown(view.resetDevicePixelRatio);

    Future<void> boot({
      required InventoryStore store,
      required SettingsStore settings,
      required AuthStore auth,
    }) async {
      await tester.pumpWidget(
        RepaintBoundary(
          key: const Key('shot'),
          child: EquipmentAccountingApp(
            store: store,
            settings: settings,
            auth: auth,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
    }

    Future<void> settle() async {
      try {
        await tester.pumpAndSettle(
          const Duration(milliseconds: 80),
          EnginePhase.sendSemanticsUpdate,
          const Duration(seconds: 2),
        );
      } catch (_) {}
    }

    Future<void> shoot(String name) async {
      await settle();
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const Key('shot')),
      );
      final image = await tester.runAsync(
        () => boundary.toImage(pixelRatio: 2),
      );
      final data = await tester.runAsync(
        () => image!.toByteData(format: ui.ImageByteFormat.png),
      );
      final file = File('docs/practice_docs/screens/$name.png');
      file.parent.createSync(recursive: true);
      file.writeAsBytesSync(data!.buffer.asUint8List());
      image!.dispose();
    }

    Future<InventoryStore> readyStore() async {
      final store = InventoryStore();
      await store.initialize();
      return store;
    }

    Future<SettingsStore> readySettings() async {
      final settings = SettingsStore();
      await settings.load();
      return settings;
    }

    final store = await readyStore();
    final settings = await readySettings();
    final auth = AuthStore();
    await auth.load();

    await boot(store: store, settings: settings, auth: auth);
    await shoot('01_login');

    await tester.tap(find.textContaining('Зарегистрир'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await shoot('02_register');

    await auth.register(
      login: 'evgeniy',
      password: '1234',
      fullName: 'Костин Евгений',
      role: 'Системный администратор',
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await shoot('03_home');

    await tester.tap(find.text('Техника'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await shoot('04_equipment');

    await tester.tap(find.text('MacBook Pro 16"').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await shoot('05_detail');
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Добавить'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await shoot('06_form');
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Операции'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await shoot('07_inventory');

    await tester.tap(find.text('Перемещения'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await shoot('08_transfers');

    await tester.tap(find.text('Ремонты'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await shoot('09_repairs');

    await tester.tap(find.text('Отчёты'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await shoot('10_reports');

    await tester.tap(find.text('Профиль'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await shoot('11_profile');

    final accountant = AuthStore();
    await accountant.load();
    await accountant.register(
      login: 'buh',
      password: '1234',
      fullName: 'Соколова Лариса',
      role: 'Бухгалтер',
    );
    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('shot'),
        child: EquipmentAccountingApp(
          store: store,
          settings: settings,
          auth: accountant,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await shoot('12_accountant');
  });
}
