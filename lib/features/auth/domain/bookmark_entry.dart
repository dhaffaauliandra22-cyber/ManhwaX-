final class BookmarkEntry {
  const BookmarkEntry({
    required this.mangaId,
    required this.mangaTitle,
    required this.coverUrl,
    required this.createdAt,
  });

  final String mangaId;
  final String mangaTitle;
  final String? coverUrl;
  final DateTime? createdAt;

  factory BookmarkEntry.fromJson(Map<String, dynamic> json) {
    return BookmarkEntry(
      mangaId: json['manga_id'] is String ? json['manga_id'] as String : '',
      mangaTitle: json['manga_title'] is String
          ? json['manga_title'] as String
          : '',
      coverUrl: json['cover_url'] is String
          ? json['cover_url'] as String
          : null,
      createdAt: json['created_at'] is String
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }
}
