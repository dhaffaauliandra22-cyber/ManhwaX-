final class Comic {
  const Comic({
    required this.id,
    required this.title,
    required this.coverUrl,
    required this.synopsis,
    required this.status,
    required this.rating,
    required this.viewCount,
    required this.genres,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String? coverUrl;
  final String synopsis;
  final String status;
  final double? rating;
  final int viewCount;
  final List<String> genres;
  final DateTime? updatedAt;
}
