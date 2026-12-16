import '../domain/chapter.dart';
import '../domain/comic.dart';
import 'comic_dto.dart';

abstract final class MangaDexMapper {
  static Comic comic(Map<String, dynamic> json) {
    return ComicDto.fromMangaDex(json).toDomain();
  }

  static Chapter? chapter(Map<String, dynamic> json) {
    final attributes = _map(json['attributes']);
    final chapterId = json['id'];
    if (attributes == null || chapterId is! String || chapterId.isEmpty) {
      return null;
    }

    final relationships = json['relationships'];
    String? comicId;
    if (relationships is List) {
      for (final value in relationships) {
        final relationship = _map(value);
        if (relationship?['type'] == 'manga' &&
            relationship?['id'] is String) {
          comicId = relationship!['id'] as String;
          break;
        }
      }
    }
    final rawNumber = attributes['chapter'];
    final number = rawNumber is String
        ? double.tryParse(rawNumber)
        : rawNumber is num
            ? rawNumber.toDouble()
            : null;

    return Chapter(
      id: chapterId,
      comicId: comicId ?? '',
      number: number ?? 0,
      title: attributes['title'] is String
          ? attributes['title'] as String
          : '',
      pageUrls: const [],
    );
  }

  static List<String> pageUrls(Map<String, dynamic> json) {
    final baseUrl = json['baseUrl'];
    final chapter = _map(json['chapter']);
    final hash = chapter?['hash'];
    final rawPages = chapter?['data'];
    if (baseUrl is! String ||
        hash is! String ||
        hash.isEmpty ||
        rawPages is! List) {
      throw const FormatException('MangaDex returned an invalid page manifest.');
    }

    final baseUri = Uri.tryParse(baseUrl);
    if (baseUri == null ||
        !_isMangaDexHost(baseUri.host) ||
        baseUri.scheme != 'https') {
      throw const FormatException('MangaDex returned an untrusted image host.');
    }

    return List<String>.unmodifiable(
      rawPages.whereType<String>().where((page) => page.isNotEmpty).map(
            (page) => baseUri
                .resolve(
                  'data/${Uri.encodeComponent(hash)}/${Uri.encodeComponent(page)}',
                )
                .toString(),
          ),
    );
  }
}

Map<String, dynamic>? _map(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return null;
}

bool _isMangaDexHost(String host) {
  return host == 'mangadex.org' ||
      host.endsWith('.mangadex.org') ||
      host == 'mangadex.network' ||
      host.endsWith('.mangadex.network');
}
