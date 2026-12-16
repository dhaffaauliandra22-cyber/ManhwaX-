# MangaReader

MangaReader is a Flutter comic and webtoon reader using the public MangaDex REST API.
FastAPI handles Google sign-in and syncs user profiles, reading progress, history, and bookmarks.

## Requirements

- Flutter stable
- Dart 3.6+
- Android SDK
- Python 3.12+

## Run the Flutter app

```bash
cd manga_reader
flutter pub get
flutter run \
  --dart-define=MANGADEX_API_BASE_URL=https://api.mangadex.org \
  --dart-define=BACKEND_API_URL=https://manhwax-api.onrender.com \
  --dart-define=GOOGLE_SERVER_CLIENT_ID=your-web-oauth-client-id.apps.googleusercontent.com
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
cp .env.example .env
uvicorn app.main:app --reload
```

The backend uses SQLite for local development and accepts a PostgreSQL
`DATABASE_URL` for deployment. Configure `GOOGLE_CLIENT_IDS` with the allowed
Google OAuth web client ID(s), and set `JWT_SECRET` to at least 32 random bytes.
The API verifies Google ID tokens and issues its own bearer session token.
Authenticated account endpoints provide profile, reading history/progress, and
bookmarks under `/api/v1/users/me`. Keep `.env` and all OAuth client secrets out
of source control.

For Android Google Sign-In, configure an Android OAuth client for the app's
package name and signing certificate SHA-1, plus a Web OAuth client ID. Set the
Web client ID as `GOOGLE_CLIENT_IDS` on the backend and
`GOOGLE_SERVER_CLIENT_ID` in the Flutter build. The backend must be deployed
over HTTPS before account sync works. GitHub Actions can receive
`BACKEND_API_URL` and `GOOGLE_SERVER_CLIENT_ID` as repository Actions variables.

## Deploy the backend

The root `render.yaml` defines a Render web service and PostgreSQL database.
Create a Render account, choose **New → Blueprint**, and connect this repository.
Enter the Google Web OAuth client ID when Render prompts for `GOOGLE_CLIENT_IDS`.
After the service is live, set the GitHub Actions variables `BACKEND_API_URL`
and `GOOGLE_SERVER_CLIENT_ID`, then dispatch the CI workflow to build an APK
configured for the deployed backend. The free PostgreSQL plan is for evaluation;
move to a paid plan before relying on long-term account data.

## Build an APK on GitHub

Push this repository to GitHub. The `CI` workflow builds a debug APK on pushes,
pull requests, and manual runs. To download it, open the completed workflow run
in the repository's **Actions** tab, then download the
`mangareader-debug-apk` artifact. Artifacts are retained for seven days.
For a manual run, provide `backend_api_url` and `google_server_client_id` as
workflow inputs to build an APK configured for the deployed backend and Google
Web OAuth client. Repository Actions variables with the same names are optional
fallbacks.
