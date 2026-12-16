# MangaReader

MangaReader is a Flutter comic and webtoon reader using the public MangaDex REST API.
The FastAPI directory is an optional backend scaffold and is not required by the mobile app.

## Requirements

- Flutter stable
- Dart 3.6+
- Android SDK
- Python 3.12+

## Run the Flutter app

```bash
cd manga_reader
flutter pub get
flutter run --dart-define=MANGADEX_API_BASE_URL=https://api.mangadex.org
```

The mobile app queries MangaDex directly for manga metadata, chapter feeds, and
chapter image manifests. Catalog requests exclude MangaDex's `manga` and
`pornographic` content ratings. API use does not grant rights to redistribute
the content; comply with MangaDex's terms and applicable content licenses.

## Run the backend

```bash
cd manga_reader/backend
python -m venv .venv
. .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload
```

## Build an APK on GitHub

Push this repository to GitHub. The `CI` workflow builds a debug APK on pushes,
pull requests, and manual runs. To download it, open the completed workflow run
in the repository's **Actions** tab, then download the
`mangareader-debug-apk` artifact. Artifacts are retained for seven days.
