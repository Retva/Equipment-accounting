import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';

import '../../data/auth_store.dart';
import '../../theme/app_colors.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/neon_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _registerMode = false;

  final _loginController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  String _role = AppRoles.all.first;

  bool _obscure = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });

    final auth = context.read<AuthStore>();
    final error = _registerMode
        ? await auth.register(
            login: _loginController.text,
            password: _passwordController.text,
            fullName: _nameController.text,
            role: _role,
            email: _emailController.text,
          )
        : await auth.login(
            login: _loginController.text,
            password: _passwordController.text,
          );

    if (!mounted) return;
    if (error == null) return;
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasUsers = context.watch<AuthStore>().hasUsers;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 36, 24, 28),
          children: [
            const Icon(
              PhosphorIconsBold.package,
              size: 48,
              color: AppColors.neon,
            ),
            const SizedBox(height: 16),
            Text(
              'Учёт оборудования',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              _registerMode
                  ? 'Создание рабочего аккаунта'
                  : 'Войдите в рабочий аккаунт',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 28),
            GlassCard(
              child: Column(
                children: [
                  if (_registerMode) ...[
                    TextField(
                      controller: _nameController,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'ФИО',
                        prefixIcon: Icon(PhosphorIconsBold.identificationCard),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextField(
                    controller: _loginController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Логин',
                      prefixIcon: Icon(PhosphorIconsBold.user),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _passwordController,
                    obscureText: _obscure,
                    onSubmitted: (_) => _busy ? null : _submit(),
                    decoration: InputDecoration(
                      labelText: 'Пароль',
                      prefixIcon: const Icon(PhosphorIconsBold.lock),
                      suffixIcon: IconButton(
                        onPressed: () => setState(() => _obscure = !_obscure),
                        icon: Icon(
                          _obscure
                              ? PhosphorIconsBold.eye
                              : PhosphorIconsBold.eyeSlash,
                        ),
                      ),
                    ),
                  ),
                  if (_registerMode) ...[
                    const SizedBox(height: 12),
                    InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Должность',
                        prefixIcon: Icon(PhosphorIconsBold.briefcase),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _role,
                          isExpanded: true,
                          dropdownColor: AppColors.surfaceElevated,
                          items: AppRoles.all
                              .map(
                                (role) => DropdownMenuItem(
                                  value: role,
                                  child: Text(role),
                                ),
                              )
                              .toList(),
                          onChanged: _busy
                              ? null
                              : (value) {
                                  if (value == null) return;
                                  setState(() => _role = value);
                                },
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email (необязательно)',
                        prefixIcon: Icon(PhosphorIconsBold.envelope),
                      ),
                    ),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: const TextStyle(color: AppColors.red),
                    ),
                  ],
                  const SizedBox(height: 18),
                  NeonButton(
                    label: _busy
                        ? (_registerMode ? 'Создание…' : 'Вход…')
                        : (_registerMode ? 'Создать аккаунт' : 'Войти'),
                    icon: _registerMode
                        ? PhosphorIconsBold.userPlus
                        : PhosphorIconsBold.signIn,
                    onPressed: _busy ? null : _submit,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            TextButton(
              onPressed: _busy
                  ? null
                  : () => setState(() {
                        _registerMode = !_registerMode;
                        _error = null;
                      }),
              child: Text(
                _registerMode
                    ? 'Уже есть аккаунт? Войти'
                    : (hasUsers
                        ? 'Создать новый аккаунт'
                        : 'Зарегистрировать аккаунт'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
