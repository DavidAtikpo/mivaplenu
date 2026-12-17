import 'package:flutter/material.dart';
import 'package:mivaplenu/core/api_client.dart';
import 'package:mivaplenu/core/config.dart';
import 'package:mivaplenu/core/theme.dart';
import 'package:mivaplenu/features/auth/auth_controller.dart';
import 'package:mivaplenu/features/auth/auth_repository.dart';
import 'package:mivaplenu/features/auth/login_page.dart';
import 'package:mivaplenu/features/auth/register_page.dart';
import 'package:mivaplenu/features/auth/session_store.dart';
import 'package:mivaplenu/features/home/home_feed.dart';
import 'package:mivaplenu/features/home/home_page.dart';
import 'package:mivaplenu/features/home/welcome_page.dart';

class AuthScope extends InheritedNotifier<AuthController> {
  const AuthScope({
    required AuthController controller,
    required super.child,
    super.key,
  }) : super(notifier: controller);

  static AuthController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AuthScope>();
    assert(scope != null, 'AuthScope est absent');
    return scope!.notifier!;
  }
}

class MivaplenuApp extends StatefulWidget {
  const MivaplenuApp({
    this.store,
    this.repository,
    this.loadHome,
    super.key,
  });

  final SessionStore? store;
  final AuthRepository? repository;
  final Future<HomeFeed> Function()? loadHome;

  @override
  State<MivaplenuApp> createState() => _MivaplenuAppState();
}

class _MivaplenuAppState extends State<MivaplenuApp> {
  late final AuthController controller;
  late final Future<HomeFeed> feed;

  @override
  void initState() {
    super.initState();
    feed = widget.loadHome?.call() ?? loadHomeFeed();
    final store = widget.store ?? SecureSessionStore();
    final repository = widget.repository ??
        AuthRepository(ApiClient(baseUrl: apiBaseUrl, session: store));
    controller = AuthController(repository: repository, store: store);
    controller.restore();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthScope(
      controller: controller,
      child: MaterialApp(
        title: 'Mivaplenu',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: AnimatedBuilder(
          animation: controller,
          builder: (context, _) {
            return switch (controller.phase) {
              AuthPhase.restoring => const _Splash(),
              AuthPhase.anonymous => _AuthFlow(feed: feed),
              AuthPhase.authenticated => const HomePage(),
            };
          },
        ),
      ),
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image(
              image: AssetImage('assets/brand/logo.jpg'),
              height: 120,
            ),
            SizedBox(height: 24),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}

class _AuthFlow extends StatelessWidget {
  const _AuthFlow({required this.feed});

  final Future<HomeFeed> feed;

  @override
  Widget build(BuildContext context) {
    return Navigator(
      onGenerateRoute: (settings) {
        final page = switch (settings.name) {
          '/login' => const LoginPage(),
          '/register' => RegisterPage(
              initialRole: settings.arguments is String ? settings.arguments! as String : 'CLIENT',
            ),
          _ => WelcomePage(feed: feed),
        };
        return MaterialPageRoute<void>(builder: (_) => page, settings: settings);
      },
    );
  }
}
