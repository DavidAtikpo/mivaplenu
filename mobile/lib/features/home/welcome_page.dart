import 'package:flutter/material.dart';
import 'package:mivaplenu/core/theme.dart';
import 'package:mivaplenu/features/home/home_feed.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({required this.feed, super.key});

  final Future<HomeFeed> feed;

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  final _posts = GlobalKey();
  final _news = GlobalKey();
  final _events = GlobalKey();

  Future<void> _show(GlobalKey key) async {
    final target = key.currentContext;
    if (target == null) {
      return;
    }
    await Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
      alignment: 0,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 960;
          final phone = constraints.maxWidth < 720;
          return Column(
            children: [
              const _Awning(),
              _SiteHeader(
                wide: wide,
                phone: phone,
                onPosts: () => _show(_posts),
                onNews: () => _show(_news),
                onEvents: () => _show(_events),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth > 1088
                        ? 1040.0
                        : constraints.maxWidth;
                    return Align(
                      alignment: Alignment.topCenter,
                      child: SizedBox(
                        width: width,
                        child: FutureBuilder<HomeFeed>(
                          future: widget.feed,
                          builder: (context, snapshot) {
                            final data = snapshot.data ?? HomeFeed.empty;
                            return SingleChildScrollView(
                              padding: const EdgeInsets.fromLTRB(24, 8, 24, 48),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _Section(
                                    key: _posts,
                                    title: 'Postes',
                                    empty: 'Aucun poste publié.',
                                    children: [
                                      for (final post in data.posts)
                                        _PostCard(post: post),
                                    ],
                                  ),
                                  const SizedBox(height: 36),
                                  _Section(
                                    key: _news,
                                    title: 'Actualités',
                                    empty: 'Aucune actualité publiée.',
                                    children: [
                                      for (final item in data.news)
                                        _NewsCard(item: item),
                                    ],
                                  ),
                                  const SizedBox(height: 36),
                                  _Section(
                                    key: _events,
                                    title: 'Événements',
                                    empty: 'Aucun événement publié.',
                                    children: [
                                      for (final event in data.events)
                                        _EventCard(event: event),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Awning extends StatelessWidget {
  const _Awning();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 12,
      child: Row(
        children: [
          for (var stripe = 0; stripe < 8; stripe++)
            Expanded(
              child: ColoredBox(
                color: stripe.isEven ? AppColors.green : AppColors.gold,
              ),
            ),
        ],
      ),
    );
  }
}

class _SiteHeader extends StatefulWidget {
  const _SiteHeader({
    required this.wide,
    required this.phone,
    required this.onPosts,
    required this.onNews,
    required this.onEvents,
  });

  final bool wide;
  final bool phone;
  final VoidCallback onPosts;
  final VoidCallback onNews;
  final VoidCallback onEvents;

  @override
  State<_SiteHeader> createState() => _SiteHeaderState();
}

class _SiteHeaderState extends State<_SiteHeader> {
  var _menuOpen = false;

  void _choose(VoidCallback action) {
    setState(() => _menuOpen = false);
    action();
  }

  @override
  Widget build(BuildContext context) {
    final brand = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset('assets/brand/logo.jpg', height: 52, fit: BoxFit.contain),
        const SizedBox(width: 12),
        const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Mivaplenu',
              style: TextStyle(
                color: AppColors.navy,
                fontWeight: FontWeight.w800,
                fontSize: 20,
              ),
            ),
            Text(
              'Préfecture des Lacs',
              style: TextStyle(
                color: AppColors.green,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ],
    );
    final links = [
      _NavLink(label: 'Postes', onTap: () => _choose(widget.onPosts)),
      _NavLink(label: 'Actualités', onTap: () => _choose(widget.onNews)),
      _NavLink(label: 'Événements', onTap: () => _choose(widget.onEvents)),
    ];
    final nav = Row(mainAxisSize: MainAxisSize.min, children: links);
    final signIn = OutlinedButton(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 40),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      onPressed: () => Navigator.of(context).pushNamed('/login'),
      child: const Text('Se connecter'),
    );
    final signUp = FilledButton(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 40),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      onPressed: () => Navigator.of(context).pushNamed('/register'),
      child: const Text('Créer un compte'),
    );
    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [signIn, const SizedBox(width: 8), signUp],
    );

    return Material(
      color: Colors.white,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.line)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          child: widget.wide
              ? Row(
                  children: [
                    brand,
                    const SizedBox(width: 28),
                    nav,
                    const Spacer(),
                    actions,
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    widget.phone
                        ? Row(
                            children: [
                              Image.asset(
                                'assets/brand/logo.jpg',
                                height: 44,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Mivaplenu',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: AppColors.navy,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 20,
                                      ),
                                    ),
                                    Text(
                                      'Préfecture des Lacs',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: AppColors.green,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Menu',
                                color: AppColors.navy,
                                onPressed: () =>
                                    setState(() => _menuOpen = !_menuOpen),
                                icon: Icon(
                                  _menuOpen ? Icons.close : Icons.menu,
                                ),
                              ),
                            ],
                          )
                        : brand,
                    if (widget.phone && _menuOpen) ...[
                      const SizedBox(height: 4),
                      ...links,
                      const SizedBox(height: 8),
                      signIn,
                      const SizedBox(height: 8),
                      signUp,
                    ],
                    if (!widget.phone) ...[
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: links,
                      ),
                      const SizedBox(height: 8),
                      actions,
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.navy,
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: 12),
      ),
      onPressed: onTap,
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    super.key,
    required this.title,
    required this.empty,
    required this.children,
  });

  final String title;
  final String empty;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            width: 42,
            height: 6,
            decoration: BoxDecoration(
              color: AppColors.gold,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(color: AppColors.navy, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        if (children.isEmpty) Text(empty),
        ...children,
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: child,
    );
  }
}

class _PostCard extends StatelessWidget {
  const _PostCard({required this.post});

  final FeedPost post;

  @override
  Widget build(BuildContext context) {
    final place = post.place;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            postKindLabel(post.kind),
            style: const TextStyle(
              color: AppColors.green,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            post.title,
            style: const TextStyle(
              color: AppColors.navy,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
          if (place != null && place.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(place),
          ],
          const SizedBox(height: 8),
          Text(post.description),
        ],
      ),
    );
  }
}

class _NewsCard extends StatelessWidget {
  const _NewsCard({required this.item});

  final FeedNews item;

  @override
  Widget build(BuildContext context) {
    final day = formatDay(item.publishedAt);
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (day.isNotEmpty)
            Text(
              day,
              style: const TextStyle(
                color: AppColors.greenDeep,
                fontWeight: FontWeight.w600,
              ),
            ),
          const SizedBox(height: 4),
          Text(
            item.title,
            style: const TextStyle(
              color: AppColors.navy,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 8),
          Text(item.summary),
        ],
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({required this.event});

  final FeedEvent event;

  @override
  Widget build(BuildContext context) {
    final day = formatDay(event.startsAt);
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            day.isEmpty ? event.place : '$day · ${event.place}',
            style: const TextStyle(
              color: AppColors.green,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            event.title,
            style: const TextStyle(
              color: AppColors.navy,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 8),
          Text(event.description),
        ],
      ),
    );
  }
}
