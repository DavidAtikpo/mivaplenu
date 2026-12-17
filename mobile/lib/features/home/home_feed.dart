import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mivaplenu/core/config.dart';

class HomeFeed {
  const HomeFeed({
    required this.posts,
    required this.news,
    required this.events,
  });

  final List<FeedPost> posts;
  final List<FeedNews> news;
  final List<FeedEvent> events;

  static const empty = HomeFeed(posts: [], news: [], events: []);

  factory HomeFeed.fromJson(Map<String, dynamic> json) {
    return HomeFeed(
      posts: _maps(json['posts']).map(FeedPost.fromJson).toList(),
      news: _maps(json['news']).map(FeedNews.fromJson).toList(),
      events: _maps(json['events']).map(FeedEvent.fromJson).toList(),
    );
  }
}

class FeedPost {
  const FeedPost({
    required this.title,
    required this.kind,
    required this.description,
    this.place,
    this.publishedAt,
  });

  final String title;
  final String kind;
  final String description;
  final String? place;
  final DateTime? publishedAt;

  factory FeedPost.fromJson(Map<String, dynamic> json) {
    return FeedPost(
      title: json['title'] as String? ?? '',
      kind: json['kind'] as String? ?? '',
      description: json['description'] as String? ?? '',
      place: json['place'] as String?,
      publishedAt: _date(json['publishedAt']),
    );
  }
}

class FeedNews {
  const FeedNews({
    required this.title,
    required this.summary,
    this.publishedAt,
  });

  final String title;
  final String summary;
  final DateTime? publishedAt;

  factory FeedNews.fromJson(Map<String, dynamic> json) {
    return FeedNews(
      title: json['title'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      publishedAt: _date(json['publishedAt']),
    );
  }
}

class FeedEvent {
  const FeedEvent({
    required this.title,
    required this.description,
    required this.place,
    this.startsAt,
  });

  final String title;
  final String description;
  final String place;
  final DateTime? startsAt;

  factory FeedEvent.fromJson(Map<String, dynamic> json) {
    return FeedEvent(
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      place: json['place'] as String? ?? '',
      startsAt: _date(json['startsAt']),
    );
  }
}

Future<HomeFeed> loadHomeFeed() async {
  try {
    final response = await http
        .get(Uri.parse('$apiBaseUrl/api/v1/home'))
        .timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) {
      return HomeFeed.empty;
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      return HomeFeed.empty;
    }
    return HomeFeed.fromJson(decoded);
  } catch (_) {
    return HomeFeed.empty;
  }
}

String postKindLabel(String kind) {
  switch (kind) {
    case 'EMPLOI':
      return 'Emploi';
    case 'STAGE':
      return 'Stage';
    case 'APPRENTISSAGE':
      return 'Apprentissage';
    default:
      return kind;
  }
}

String formatDay(DateTime? date) {
  if (date == null) {
    return '';
  }
  final local = date.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  return '$day/$month/${local.year}';
}

List<Map<String, dynamic>> _maps(Object? value) {
  if (value is! List) {
    return const [];
  }
  return [
    for (final item in value)
      if (item is Map<String, dynamic>) item,
  ];
}

DateTime? _date(Object? value) {
  if (value is! String || value.isEmpty) {
    return null;
  }
  return DateTime.tryParse(value);
}
