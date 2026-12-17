import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mivaplenu/app.dart';
import 'package:mivaplenu/core/api_client.dart';
import 'package:mivaplenu/features/auth/auth_models.dart';
import 'package:mivaplenu/features/auth/auth_repository.dart';
import 'package:mivaplenu/features/auth/session_store.dart';
import 'package:mivaplenu/features/home/home_feed.dart';

void main() {
  test('libellé du rôle apprenti', () {
    expect(roleLabel('APPRENTICE'), 'Apprenti');
    expect(roleLabel('MASTER_ARTISAN'), 'Maître artisan');
  });

  testWidgets('l’accueil mène à la connexion', (tester) async {
    final store = MemorySessionStore();
    await tester.pumpWidget(
      MivaplenuApp(
        store: store,
        repository: AuthRepository(
          ApiClient(baseUrl: 'http://localhost', session: store),
        ),
        loadHome: () async => const HomeFeed(
          posts: [
            FeedPost(
              title: 'Aide couturier',
              kind: 'EMPLOI',
              description: 'Atelier à Aného, cinq jours par semaine.',
              place: 'Aného',
            ),
          ],
          news: [
            FeedNews(
              title: 'Rentrée des ateliers',
              summary: 'Les inscriptions ouvrent lundi.',
            ),
          ],
          events: [
            FeedEvent(
              title: 'Forum des métiers',
              description: 'Rencontre entre maîtres artisans et apprentis.',
              place: 'Glidji',
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mivaplenu'), findsOneWidget);
    expect(find.text('Postes'), findsNWidgets(2));
    expect(find.text('Aide couturier'), findsOneWidget);
    expect(find.text('Cinq espaces'), findsNothing);

    final headerBottom = tester.getBottomLeft(find.text('Créer un compte')).dy;
    expect(
      tester.getTopLeft(find.text('Postes').at(1)).dy,
      greaterThan(headerBottom + 12),
    );

    await tester.tap(find.text('Actualités').first);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Actualités').at(1)).dy,
      greaterThan(headerBottom + 12),
    );

    await tester.scrollUntilVisible(find.text('Rentrée des ateliers'), 400);
    expect(find.text('Actualités'), findsNWidgets(2));

    await tester.scrollUntilVisible(find.text('Forum des métiers'), 400);
    expect(find.text('Événements'), findsNWidgets(2));
    expect(find.text('Pilote à Lacs 1'), findsNothing);

    await tester.scrollUntilVisible(find.text('Se connecter'), -400);
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();

    expect(find.text('Téléphone ou e-mail'), findsOneWidget);
  });

  testWidgets('sur téléphone les onglets sont dans le menu', (tester) async {
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final store = MemorySessionStore();
    await tester.pumpWidget(
      MivaplenuApp(
        store: store,
        repository: AuthRepository(
          ApiClient(baseUrl: 'http://localhost', session: store),
        ),
        loadHome: () async => HomeFeed.empty,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('Menu'), findsOneWidget);
    expect(find.text('Postes'), findsOneWidget);
    expect(find.text('Se connecter'), findsNothing);
    expect(find.text('Créer un compte'), findsNothing);

    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();

    expect(find.text('Postes'), findsNWidgets(2));
    expect(find.text('Actualités'), findsNWidgets(2));
    expect(find.text('Événements'), findsNWidgets(2));
    expect(find.text('Se connecter'), findsOneWidget);
    expect(find.text('Créer un compte'), findsOneWidget);

    await tester.tap(find.text('Actualités').first);
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.menu), findsOneWidget);
    expect(find.text('Actualités'), findsOneWidget);
    expect(find.text('Se connecter'), findsNothing);
    expect(
      tester.getTopLeft(find.text('Actualités')).dy,
      greaterThan(tester.getBottomLeft(find.byIcon(Icons.menu)).dy + 12),
    );

    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();
    expect(find.text('Téléphone ou e-mail'), findsOneWidget);
  });
}
