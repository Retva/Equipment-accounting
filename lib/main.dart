import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'data/auth_store.dart';
import 'data/inventory_store.dart';
import 'data/settings_store.dart';
import 'navigation/app_navigation.dart';
import 'navigation/main_shell.dart';
import 'screens/auth/login_screen.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  await initializeDateFormatting('ru');
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.navBar,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const EquipmentAccountingApp());
}

class EquipmentAccountingApp extends StatefulWidget {
  const EquipmentAccountingApp({
    super.key,
    this.store,
    this.settings,
    this.auth,
  });

  final InventoryStore? store;
  final SettingsStore? settings;
  final AuthStore? auth;

  @override
  State<EquipmentAccountingApp> createState() => _EquipmentAccountingAppState();
}

class _EquipmentAccountingAppState extends State<EquipmentAccountingApp> {
  late final InventoryStore _store;
  late final SettingsStore _settings;
  late final AuthStore _auth;
  late final AppNavigation _navigation;
  late final Future<void> _ready;

  @override
  void initState() {
    super.initState();
    _store = widget.store ?? InventoryStore();
    _settings = widget.settings ?? SettingsStore();
    _auth = widget.auth ?? AuthStore();
    _navigation = AppNavigation();
    _ready = _bootstrap();
  }

  Future<void> _bootstrap() async {
    final tasks = <Future<void>>[
      _settings.load(),
    ];
    if (widget.store == null) {
      tasks.add(_store.initialize());
    }
    if (widget.auth == null) {
      tasks.add(_auth.load());
    }
    await Future.wait(tasks);
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _store),
        ChangeNotifierProvider.value(value: _settings),
        ChangeNotifierProvider.value(value: _auth),
        ChangeNotifierProvider.value(value: _navigation),
      ],
      child: MaterialApp(
        title: 'Учёт оборудования',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        locale: const Locale('ru'),
        supportedLocales: const [Locale('ru'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: FutureBuilder<void>(
          future: _ready,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const _SplashScreen();
            }
            if (snapshot.hasError) {
              return Scaffold(
                backgroundColor: AppColors.background,
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'Ошибка запуска: ${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.red),
                    ),
                  ),
                ),
              );
            }
            return Consumer<AuthStore>(
              builder: (context, auth, _) {
                if (!auth.isLoggedIn) {
                  return const LoginScreen();
                }
                return const MainShell();
              },
            );
          },
        ),
      ),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inventory_2_outlined, size: 56, color: AppColors.neon),
            SizedBox(height: 18),
            Text(
              'Учёт оборудования',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Загрузка…',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            SizedBox(height: 28),
            SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppColors.neon,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
