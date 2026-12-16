import '../domain/comic.dart';

final class ComicDto {
  const ComicDto({
    required this.id,
    required this.title,
    this.coverUrl,
    this.synopsis = '',
    this.status = 'ongoing',
    this.rating,
    this.viewCount = 0,
    this.genres = const [],
    this.updatedAt,
  });

  final String id;
  final String title;
  final String? coverUrl;
  final String synopsis;
  final String status;
  final double? rating;
  final int viewCount;
  final List<String> genres;
  final String? updatedAt;

  factory ComicDto.fromJson(Map<String, dynamic> json) {
    final rawRating = json['rating'];
    final rawViews = json['view_count'];
    final rawGenres = json['genres'];
    return ComicDto(
      id: json['id'] is String ? json['id'] as String : '',
      title: json['title'] is String ? json['title'] as String : 'Untitled',
      coverUrl: json['cover_url'] is String ? json['cover_url'] as String : null,
      synopsis: json['synopsis'] is String ? json['synopsis'] as String : '',
      status: json['status'] is String ? json['status'] as String : 'ongoing',
      rating: rawRating is num ? rawRating.toDouble() : null,
      viewCount: rawViews is int ? rawViews : 0,
      genres: rawGenres is List
          ? rawGenres.whereType<String>().toList(growable: false)
          : const [],
      updatedAt: json['updated_at'] is String
          ? json['updated_at'] as String
          : null,
    );
  }

  factory ComicDto.fromMangaDex(Map<String, dynamic> json) {
    final attributes = _asMap(json['attributes']);
    final title = _localizedText(attributes?['title']);
    final description = _localizedText(attributes?['description']);
    final relationships = json['relationships'];
    String? coverUrl;
    final genres = <String>[];
    if (relationships is List) {
      for (final relationship in relationships) {
        final item = _asMap(relationship);
        final itemAttributes = _asMap(item?['attributes']);
        if (item?['type'] == 'cover_art' &&
            item?['id'] is String &&
            itemAttributes?['fileName'] is String) {
          coverUrl =
              'https://uploads.mangadex.org/covers/${item!['id']}/${itemAttributes!['fileName']}.256.jpg';
        }
        if (item?['type'] == 'tag') {
          final tagName = _localizedText(itemAttributes?['name']);
          if (tagName.isNotEmpty) genres.add(tagName);
        }
      }
    }

    return ComicDto(
      id: json['id'] is String ? json['id'] as String : '',
      title: title.isEmpty ? 'Untitled' : title,
      coverUrl: coverUrl,
      synopsis: description,
      status: attributes?['status'] is String
          ? attributes!['status'] as String
          : 'ongoing',
      updatedAt: attributes?['updatedAt'] is String
          ? attributes!['updatedAt'] as String
          : null,
      genres: List<String>.unmodifiable(genres),
    );
  }

  Comic toDomain() {
    return Comic(
      id: id,
      title: title,
      coverUrl: coverUrl,
      synopsis: synopsis,
      status: status,
      rating: rating,
      viewCount: viewCount,
      genres: List<String>.unmodifiable(genres),
      updatedAt: updatedAt == null ? null : DateTime.tryParse(updatedAt!),
    );
  }

  static Map<String, dynamic>? _asMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
  }

  static String _localizedText(Object? value) {
    final translations = _asMap(value);
    if (translations == null) return '';
    for (final language in const ['en', 'id', 'ja-ro', 'ja']) {
      final text = translations[language];
      if (text is String && text.isNotEmpty) return text;
    }
    for (final text in translations.values) {
      if (text is String && text.isNotEmpty) return text;
    }
    return '';
  }
}
