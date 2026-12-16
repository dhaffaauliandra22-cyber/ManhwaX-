import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

class Comics extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get coverUrl => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('ongoing'))();
  RealColumn get rating => real().nullable()();
  IntColumn get viewCount => integer().withDefault(const Constant(0))();
  TextColumn get metadata => text().withDefault(const Constant('{}'))();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Chapters extends Table {
  TextColumn get id => text()();
  TextColumn get comicId => text()();
  RealColumn get number => real()();
  TextColumn get title => text()();
  TextColumn get pageUrls => text().withDefault(const Constant('[]'))();
  DateTimeColumn get publishedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class ReadingProgress extends Table {
  TextColumn get comicId => text()();
  TextColumn get chapterId => text()();
  IntColumn get pageIndex => integer().withDefault(const Constant(0))();
  RealColumn get scrollOffset => real().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {chapterId};
}

class Bookmarks extends Table {
  TextColumn get comicId => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {comicId};
}

class DownloadJobs extends Table {
  TextColumn get id => text()();
  TextColumn get comicId => text()();
  TextColumn get chapterId => text()();
  TextColumn get status => text().withDefault(const Constant('queued'))();
  IntColumn get downloadedBytes => integer().withDefault(const Constant(0))();
  IntColumn get totalBytes => integer().withDefault(const Constant(0))();
  TextColumn get error => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => ['UNIQUE(chapter_id)'];
}

class SearchHistory extends Table {
  TextColumn get query => text()();
  DateTimeColumn get searchedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {query};
}

@DriftDatabase(
  tables: [
    Comics,
    Chapters,
    ReadingProgress,
    Bookmarks,
    DownloadJobs,
    SearchHistory,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File(p.join(directory.path, 'manga_reader.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
