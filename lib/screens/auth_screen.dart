import 'package:flutter/material.dart';

import '../data/inventory_store.dart';
import '../data/ministok_backend.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.store});

  final InventoryStore store;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _isRegistering = false;
  bool _isWorking = false;
  String? _message;
  bool _messageIsError = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isWorking = true;
      _message = null;
    });
    try {
      if (_isRegistering) {
        await widget.store.signUp(_email.text, _password.text);
      } else {
        await widget.store.signIn(_email.text, _password.text);
      }
      if (mounted && widget.store.statusMessage != null) {
        setState(() {
          _message = widget.store.statusMessage;
          _messageIsError = false;
        });
      }
    } on BackendException catch (error) {
      if (!mounted) return;
      setState(() {
        _message = switch (error.kind) {
          BackendFailure.configuration => error.message,
          BackendFailure.network =>
            'Jaringan tidak tersedia. Periksa koneksi lalu coba lagi.',
          BackendFailure.expiredSession => error.message,
          BackendFailure.rejected => error.message,
        };
        _messageIsError = true;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _message = 'Gagal menyimpan sesi: $error';
        _messageIsError = true;
      });
    } finally {
      if (mounted) setState(() => _isWorking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visibleMessage = _message ?? widget.store.statusMessage;
    final visibleMessageIsError = _message != null
        ? _messageIsError
        : visibleMessage != null;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      Icons.storefront,
                      size: 56,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'MiniStok',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isRegistering
                          ? 'Buat akun untuk menyinkronkan inventaris.'
                          : 'Masuk untuk membuka inventaris toko.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 28),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final email = (value ?? '').trim();
                        if (!email.contains('@') || !email.contains('.')) {
                          return 'Masukkan alamat email yang valid.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _password,
                      obscureText: true,
                      autofillHints: const [AutofillHints.password],
                      decoration: const InputDecoration(
                        labelText: 'Kata sandi',
                        helperText: 'Minimal 6 karakter',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if ((value ?? '').length < 6) {
                          return 'Kata sandi minimal 6 karakter.';
                        }
                        return null;
                      },
                    ),
                    if (visibleMessage != null) ...[
                      const SizedBox(height: 14),
                      Text(
                        visibleMessage,
                        style: TextStyle(
                          color: visibleMessageIsError
                              ? theme.colorScheme.error
                              : theme.colorScheme.primary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: _isWorking ? null : _submit,
                      child: _isWorking
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(_isRegistering ? 'Daftar' : 'Masuk'),
                    ),
                    TextButton(
                      onPressed: _isWorking
                          ? null
                          : () => setState(() {
                              _isRegistering = !_isRegistering;
                              _message = null;
                            }),
                      child: Text(
                        _isRegistering
                            ? 'Sudah punya akun? Masuk'
                            : 'Belum punya akun? Daftar',
                      ),
                    ),
                    if (!widget.store.isConfigured)
                      Text(
                        'Backend belum diatur. Ikuti bagian konfigurasi backend di README.md.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
