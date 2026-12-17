import 'package:flutter/material.dart';
import 'package:mivaplenu/app.dart';
import 'package:mivaplenu/core/theme.dart';
import 'package:mivaplenu/features/auth/auth_models.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    final user = auth.session?.user;
    if (user == null) {
      return const SizedBox.shrink();
    }
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          children: [
            Text(
              'Bonjour ${user.firstName}',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Text('${roleLabel(user.role)} · ${user.phone}'),
            const SizedBox(height: 20),
            if (user.pending)
              const _Notice(
                title: 'Profil en attente de validation',
                body:
                    'Un administrateur doit confirmer ce compte professionnel avant qu’il apparaisse dans l’annuaire. Vos informations restent enregistrées.',
              )
            else
              const _Notice(
                title: 'Compte ouvert',
                body:
                    'L’annuaire, les boutiques et les opportunités seront ajoutés dans les prochains modules. Aucun paiement n’est encore proposé.',
              ),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: auth.logout,
              child: const Text('Se déconnecter'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 8),
          Text(body),
        ],
      ),
    );
  }
}
