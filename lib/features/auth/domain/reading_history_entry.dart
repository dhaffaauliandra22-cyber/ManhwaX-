final class ReadingHistoryEntry {
  const ReadingHistoryEntry({
    required this.mangaId,
    required this.mangaTitle,
    required this.coverUrl,
    required this.chapterId,
    required this.chapterNumber,
    required this.pageIndex,
    required this.scrollOffset,
    required this.updatedAt,
  });

  final String mangaId;
  final String mangaTitle;
  final String? coverUrl;
  final String chapterId;
  final String? chapterNumber;
  final int pageIndex;
  final double scrollOffset;
  final DateTime? updatedAt;

  factory ReadingHistoryEntry.fromJson(Map<String, dynamic> json) {
    return ReadingHistoryEntry(
      mangaId: json['manga_id'] is String ? json['manga_id'] as String : '',
      mangaTitle: json['manga_title'] is String
          ? json['manga_title'] as String
          : '',
      coverUrl: json['cover_url'] is String
          ? json['cover_url'] as String
          : null,
      chapterId: json['chapter_id'] is String
          ? json['chapter_id'] as String
          : '',
      chapterNumber: json['chapter_number'] is String
          ? json['chapter_number'] as String
          : null,
      pageIndex: json['page_index'] is int ? json['page_index'] as int : 0,
      scrollOffset: json['scroll_offset'] is num
          ? (json['scroll_offset'] as num).toDouble()
          : 0,
      updatedAt: json['updated_at'] is String
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
    );
  }
}
