import 'package:flutter/material.dart';
import 'package:mivaplenu/app.dart';
import 'package:mivaplenu/features/auth/auth_models.dart';
import 'package:mivaplenu/features/auth/login_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({this.initialRole = 'CLIENT', super.key});

  final String initialRole;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _form = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  late String _role;

  @override
  void initState() {
    super.initState();
    _role = widget.initialRole;
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) {
      return;
    }
    await AuthScope.of(context).register(
      firstName: _firstName.text.trim(),
      lastName: _lastName.text.trim(),
      phone: _phone.text.trim(),
      email: _email.text,
      password: _password.text,
      role: _role,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Créer un compte'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          children: [
            const Wordmark(subtitle: 'Un compte, un rôle. Le choix se fait ici.'),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final role in registerableRoles)
                  ChoiceChip(
                    label: Text(roleLabel(role)),
                    selected: _role == role,
                    onSelected: (_) => setState(() => _role = role),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Form(
              key: _form,
              child: Column(
                children: [
                  TextFormField(
                    controller: _firstName,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Prénom'),
                    validator: _name,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _lastName,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Nom'),
                    validator: _name,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Téléphone',
                      hintText: '90 00 00 00',
                      prefixText: '+228 ',
                    ),
                    validator: (value) {
                      final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
                      if (!RegExp(r'^(228)?\d{8}$').hasMatch(digits)) {
                        return '8 chiffres, indicatif du Togo.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'E-mail (facultatif)'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _password,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Mot de passe'),
                    validator: (value) {
                      final text = value ?? '';
                      final ok = text.length >= 8 &&
                          RegExp(r'[A-Za-zÀ-ÿ]').hasMatch(text) &&
                          RegExp(r'\d').hasMatch(text);
                      if (!ok) {
                        return '8 caractères, une lettre et un chiffre.';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
            if (auth.error != null) ...[
              const SizedBox(height: 12),
              Text(auth.error!),
            ],
            const SizedBox(height: 18),
            FilledButton(
              onPressed: auth.busy ? null : _submit,
              child: Text(auth.busy ? 'Création…' : 'Créer le compte'),
            ),
          ],
        ),
      ),
    );
  }

  String? _name(String? value) {
    final text = value?.trim() ?? '';
    if (text.length < 2) {
      return 'Au moins 2 lettres.';
    }
    return null;
  }
}
