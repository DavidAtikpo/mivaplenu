import 'package:flutter/material.dart';
import 'package:mivaplenu/app.dart';
import 'package:mivaplenu/core/theme.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _identifier = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) {
      return;
    }
    await AuthScope.of(context).login(_identifier.text.trim(), _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Connexion')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          children: [
            const _Wordmark(subtitle: 'Connectez artisans, apprentis et clients des Lacs.'),
            const SizedBox(height: 28),
            Form(
              key: _form,
              child: Column(
                children: [
                  TextFormField(
                    controller: _identifier,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Téléphone ou e-mail',
                      hintText: '90 00 00 00',
                    ),
                    validator: (value) =>
                        value == null || value.trim().isEmpty ? 'Champ obligatoire.' : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _password,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Mot de passe'),
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Champ obligatoire.' : null,
                    onFieldSubmitted: (_) => _submit(),
                  ),
                ],
              ),
            ),
            if (auth.error != null) ...[
              const SizedBox(height: 12),
              Text(auth.error!, style: const TextStyle(color: AppColors.navyDark, fontWeight: FontWeight.w600)),
            ],
            const SizedBox(height: 18),
            FilledButton(
              onPressed: auth.busy ? null : _submit,
              child: Text(auth.busy ? 'Connexion…' : 'Se connecter'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context).pushNamed('/register'),
              child: const Text('Créer un compte'),
            ),
          ],
        ),
      ),
    );
  }
}

class Wordmark extends StatelessWidget {
  const Wordmark({required this.subtitle, super.key});

  final String subtitle;

  @override
  Widget build(BuildContext context) => _Wordmark(subtitle: subtitle);
}

class _Wordmark extends StatelessWidget {
  const _Wordmark({required this.subtitle});

  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Image.asset(
            'assets/brand/logo.jpg',
            height: 168,
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: 56,
          height: 8,
          decoration: BoxDecoration(
            color: AppColors.gold,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Mivaplenu',
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.8,
              ),
        ),
        const SizedBox(height: 6),
        Text(
          'Préfecture des Lacs',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.green,
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 8),
        Text(subtitle),
      ],
    );
  }
}
