# MangaReader

MangaReader is a feature-first Flutter comic and webtoon reader with an optional FastAPI backend.

## Requirements

- Flutter stable
- Dart 3.6+
- Android SDK
- Python 3.12+

## Run the Flutter app

```bash
cd manga_reader
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run --dart-define=API_BASE_URL=https://api.example.com
```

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
