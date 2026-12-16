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
}
