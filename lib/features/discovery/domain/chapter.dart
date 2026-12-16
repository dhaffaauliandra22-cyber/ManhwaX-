final class Chapter {
  const Chapter({
    required this.id,
    required this.comicId,
    required this.number,
    required this.title,
    required this.pageUrls,
  });

  final String id;
  final String comicId;
  final double number;
  final String title;
  final List<String> pageUrls;
}
