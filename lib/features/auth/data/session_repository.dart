import 'package:dio/dio.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/config/env_config.dart';
import '../../../core/storage/secure_storage.dart';
import '../domain/bookmark_entry.dart';
import '../domain/reading_history_entry.dart';
import '../domain/user_profile.dart';

class SessionRepository {
  SessionRepository({
    required Dio dio,
    required SecureSessionStorage storage,
    GoogleSignIn? googleSignIn,
  })  : _dio = dio,
        _storage = storage,
        _googleSignIn = googleSignIn ??
            GoogleSignIn(
              serverClientId: EnvConfig.googleServerClientId,
              scopes: const ['email'],
            );

  final Dio _dio;
  final SecureSessionStorage _storage;
  final GoogleSignIn _googleSignIn;

  Future<UserProfile?> currentUser() async {
    final token = await _storage.getAccessToken();
    if (token == null || token.isEmpty) return null;
    try {
      final response = await _dio.get<Map<String, dynamic>>('/api/v1/users/me');
      return _parseUser(response.data);
    } on DioException catch (error) {
      if (error.response?.statusCode == 401) {
        await _storage.clear();
        return null;
      }
      rethrow;
    }
  }

  Future<UserProfile?> signInWithGoogle() async {
    if (EnvConfig.googleServerClientId.isEmpty) {
      throw StateError(
        'Set GOOGLE_SERVER_CLIENT_ID to the Web OAuth client ID before signing in.',
      );
    }
    final account = await _googleSignIn.signIn();
    if (account == null) return null;
    final idToken = (await account.authentication).idToken;
    if (idToken == null || idToken.isEmpty) {
      throw StateError('Google sign-in did not return an ID token.');
    }
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/auth/google',
      data: {'id_token': idToken},
    );
    final body = response.data;
    final data = _map(body?['data']);
    final accessToken = data?['access_token'];
    final user = _map(data?['user']);
    if (body?['success'] != true ||
        data == null ||
        accessToken is! String ||
        accessToken.isEmpty ||
        user == null) {
      throw const FormatException('The backend returned an invalid session.');
    }
    await _storage.saveAccessToken(accessToken);
    return UserProfile.fromJson(user);
  }

  Future<void> signOut() async {
    await _storage.clear();
    await _googleSignIn.signOut();
  }

  Future<List<ReadingHistoryEntry>> getHistory() async {
    final body = await _getList('/api/v1/users/me/history');
    return body
        .map(ReadingHistoryEntry.fromJson)
        .toList(growable: false);
  }

  Future<List<BookmarkEntry>> getBookmarks() async {
    final body = await _getList('/api/v1/users/me/bookmarks');
    return body.map(BookmarkEntry.fromJson).toList(growable: false);
  }

  Future<void> saveProgress({
    required String mangaId,
    required String mangaTitle,
    required String chapterId,
    required int pageIndex,
    required double scrollOffset,
    String? coverUrl,
    String? chapterNumber,
  }) async {
    await _dio.put<void>(
      '/api/v1/users/me/progress/${Uri.encodeComponent(chapterId)}',
      data: {
        'manga_id': mangaId,
        'manga_title': mangaTitle,
        'cover_url': coverUrl,
        'chapter_number': chapterNumber,
        'page_index': pageIndex,
        'scroll_offset': scrollOffset,
      },
    );
  }

  Future<void> saveBookmark({
    required String mangaId,
    required String mangaTitle,
    String? coverUrl,
  }) async {
    await _dio.put<void>(
      '/api/v1/users/me/bookmarks/${Uri.encodeComponent(mangaId)}',
      data: {'manga_title': mangaTitle, 'cover_url': coverUrl},
    );
  }

  Future<void> deleteBookmark(String mangaId) async {
    await _dio.delete<void>(
      '/api/v1/users/me/bookmarks/${Uri.encodeComponent(mangaId)}',
    );
  }

  Future<List<Map<String, dynamic>>> _getList(String path) async {
    final response = await _dio.get<Map<String, dynamic>>(path);
    final body = response.data;
    final data = body?['data'];
    if (body?['success'] != true || data is! List) {
      throw const FormatException('The backend returned an invalid list.');
    }
    return data
        .whereType<Map<String, dynamic>>()
        .toList(growable: false);
  }

  UserProfile _parseUser(Map<String, dynamic>? body) {
    final data = _map(body?['data']);
    if (body?['success'] != true || data == null) {
      throw const FormatException('The backend returned an invalid profile.');
    }
    return UserProfile.fromJson(data);
  }

  Map<String, dynamic>? _map(Object? value) {
    if (value is Map<String, dynamic>) return value;
    return null;
  }
}
