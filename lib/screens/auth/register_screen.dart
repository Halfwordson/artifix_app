import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:artifix_app/services/auth_service.dart';
import 'package:artifix_app/services/user_role_service.dart';
import 'package:artifix_app/models/user_role.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _isLoading = false;
  String? _error;

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final user = await AuthService.register(_email.text, _password.text);

      if (user == null) {
        if (mounted) {
          setState(() {
            _error = 'Registrering misslyckades. Kontrollera uppgifterna.';
            _isLoading = false;
          });
        }
        return;
      }

      await UserRoleService.setRole(UserRole.handyman);

      if (!mounted) return;
      context.go('/handyman');
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Ett fel inträffade: $e';
          _isLoading = false;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Skapa konto')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _email,
                decoration: const InputDecoration(labelText: 'E-post'),
                keyboardType: TextInputType.emailAddress,
                validator: (value) =>
                    value != null && value.contains('@') ? null : 'Ange en giltig e-post',
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _password,
                decoration: const InputDecoration(labelText: 'Lösenord'),
                obscureText: true,
                validator: (value) =>
                    value != null && value.length >= 6 ? null : 'Minst 6 tecken krävs',
              ),
              const SizedBox(height: 24),
              if (_error != null)
                Text(
                  _error!,
                  style: const TextStyle(color: Colors.red),
                ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _isLoading ? null : _register,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Skapa konto'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
