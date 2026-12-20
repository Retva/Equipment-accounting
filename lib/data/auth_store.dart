import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'role_access.dart';

class AppRoles {
  static const List<String> all = [
    'Кладовщик',
    'Инженер',
    'Системный администратор',
    'Руководитель ИТ',
    'Бухгалтер',
    'Аудитор',
    'Специалист по закупкам',
  ];

  static String normalize(String? value) {
    if (value == null || value.trim().isEmpty) return all.first;
    return all.contains(value) ? value : all.first;
  }
}

class AppUser {
  const AppUser({
    required this.id,
    required this.login,
    required this.fullName,
    required this.password,
    this.role = 'Кладовщик',
    this.email = '',
  });

  final String id;
  final String login;
  final String fullName;
  final String password;
  final String role;
  final String email;

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  String get firstName {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      // «Костин Евгений» → Евгений; «Евгений» → Евгений
      return parts.length > 2 ? parts[1] : parts.last;
    }
    return parts.first;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'login': login,
        'fullName': fullName,
        'password': password,
        'role': role,
        'email': email,
      };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'] as String,
        login: json['login'] as String,
        fullName: json['fullName'] as String,
        password: json['password'] as String,
        role: json['role'] as String? ?? 'Кладовщик',
        email: json['email'] as String? ?? '',
      );

  AppUser copyWith({
    String? fullName,
    String? role,
    String? email,
    String? password,
  }) {
    return AppUser(
      id: id,
      login: login,
      fullName: fullName ?? this.fullName,
      password: password ?? this.password,
      role: role ?? this.role,
      email: email ?? this.email,
    );
  }
}

class AuthStore extends ChangeNotifier {
  static const _usersKey = 'auth_users_v1';
  static const _sessionKey = 'auth_session_login_v1';

  final List<AppUser> _users = [];
  AppUser? _current;

  AppUser? get currentUser => _current;
  bool get isLoggedIn => _current != null;
  bool get hasUsers => _users.isNotEmpty;
  RoleAccess get access => RoleAccess.forRole(_current?.role);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_usersKey);
    _users.clear();
    if (raw != null && raw.isNotEmpty) {
      final list = jsonDecode(raw) as List<dynamic>;
      _users.addAll(
        list.map((e) => AppUser.fromJson(e as Map<String, dynamic>)),
      );
    }

    final sessionLogin = prefs.getString(_sessionKey);
    if (sessionLogin != null) {
      try {
        _current = _users.firstWhere((u) => u.login == sessionLogin);
      } catch (_) {
        _current = null;
        await prefs.remove(_sessionKey);
      }
    }
    notifyListeners();
  }

  Future<void> _persistUsers() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _usersKey,
      jsonEncode(_users.map((u) => u.toJson()).toList()),
    );
  }

  Future<void> _persistSession() async {
    final prefs = await SharedPreferences.getInstance();
    if (_current == null) {
      await prefs.remove(_sessionKey);
    } else {
      await prefs.setString(_sessionKey, _current!.login);
    }
  }

  Future<String?> register({
    required String login,
    required String password,
    required String fullName,
    String role = 'Кладовщик',
    String email = '',
  }) async {
    final normalized = login.trim().toLowerCase();
    if (normalized.isEmpty || password.isEmpty || fullName.trim().isEmpty) {
      return 'Заполните все обязательные поля';
    }
    if (password.length < 4) {
      return 'Пароль должен быть не короче 4 символов';
    }
    if (_users.any((u) => u.login == normalized)) {
      return 'Такой логин уже занят';
    }

    final user = AppUser(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      login: normalized,
      password: password,
      fullName: fullName.trim(),
      role: AppRoles.normalize(role),
      email: email.trim(),
    );
    _users.add(user);
    _current = user;
    await _persistUsers();
    await _persistSession();
    notifyListeners();
    return null;
  }

  Future<String?> login({
    required String login,
    required String password,
  }) async {
    final normalized = login.trim().toLowerCase();
    if (normalized.isEmpty || password.isEmpty) {
      return 'Введите логин и пароль';
    }
    try {
      final user = _users.firstWhere((u) => u.login == normalized);
      if (user.password != password) {
        return 'Неверный логин или пароль';
      }
      _current = user;
      await _persistSession();
      notifyListeners();
      return null;
    } catch (_) {
      return 'Неверный логин или пароль';
    }
  }

  Future<void> updateProfile({
    String? fullName,
    String? role,
    String? email,
  }) async {
    if (_current == null) return;
    final updated = _current!.copyWith(
      fullName: fullName,
      role: role == null ? null : AppRoles.normalize(role),
      email: email,
    );
    final index = _users.indexWhere((u) => u.id == updated.id);
    if (index != -1) {
      _users[index] = updated;
    }
    _current = updated;
    await _persistUsers();
    await _persistSession();
    notifyListeners();
  }

  Future<void> logout() async {
    _current = null;
    await _persistSession();
    notifyListeners();
  }
}
