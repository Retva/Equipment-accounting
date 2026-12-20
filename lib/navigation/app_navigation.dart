import 'package:flutter/foundation.dart';

/// Управление вкладками нижнего меню (для перехода с Обзора и т.п.).
class AppNavigation extends ChangeNotifier {
  int index = 0;

  void goTo(int value) {
    if (index == value) return;
    index = value;
    notifyListeners();
  }
}
