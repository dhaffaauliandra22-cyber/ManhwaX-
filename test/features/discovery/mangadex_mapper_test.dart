import 'package:flutter_test/flutter_test.dart';
import 'package:manga_reader/features/discovery/data/comic_dto.dart';
import 'package:manga_reader/features/discovery/data/mangadex_mapper.dart';

void main() {
  group('ComicDto.fromMangaDex', () {
    test('maps titles, synopsis, status, and cover relationship', () {
      final comic = ComicDto.fromMangaDex({
        'id': 'manga-id',
        'attributes': {
          'title': {'en': 'Example', 'ja': '例'},
          'description': {'en': 'Synopsis'},
          'status': 'completed',
          'updatedAt': '2025-01-02T03:04:05+00:00',
        },
        'relationships': [
          {
            'id': 'cover-id',
            'type': 'cover_art',
            'attributes': {'fileName': 'cover.jpg'},
          },
        ],
      });

      expect(comic.id, 'manga-id');
      expect(comic.title, 'Example');
      expect(comic.synopsis, 'Synopsis');
      expect(comic.status, 'completed');
      expect(
        comic.coverUrl,
        'https://uploads.mangadex.org/covers/cover-id/cover.jpg.256.jpg',
      );
    });

    test('handles missing or unexpected optional fields', () {
      final comic = ComicDto.fromMangaDex({
        'attributes': {
          'title': null,
          'description': 4,
          'status': null,
        },
        'relationships': 'invalid',
      });

      expect(comic.title, 'Untitled');
      expect(comic.synopsis, isEmpty);
      expect(comic.coverUrl, isNull);
    });
  });

  group('MangaDexMapper', () {
    test('maps chapter number and owning manga id', () {
      final chapter = MangaDexMapper.chapter({
        'id': 'chapter-id',
        'attributes': {'chapter': '12.5', 'title': 'A new start'},
        'relationships': [
          {'id': 'manga-id', 'type': 'manga'},
        ],
      });

      expect(chapter?.id, 'chapter-id');
      expect(chapter?.comicId, 'manga-id');
      expect(chapter?.number, 12.5);
      expect(chapter?.title, 'A new start');
    });

    test('resolves page manifest and rejects untrusted image hosts', () {
      final pages = MangaDexMapper.pageUrls({
        'baseUrl': 'https://uploads.mangadex.org',
        'chapter': {
          'hash': 'hash-value',
          'data': ['page-1.jpg', 'page 2.jpg'],
        },
      });

      expect(pages, [
        'https://uploads.mangadex.org/data/hash-value/page-1.jpg',
        'https://uploads.mangadex.org/data/hash-value/page%202.jpg',
      ]);
      expect(
        () => MangaDexMapper.pageUrls({
          'baseUrl': 'https://example.com',
          'chapter': {'hash': 'hash', 'data': ['page.jpg']},
        }),
        throwsFormatException,
      );
    });
  });
}
