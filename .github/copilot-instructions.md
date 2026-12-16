# Repository Agent Guidelines

- Write Dart, Python, tests, identifiers, commits, and technical documentation in English.
- Follow feature-first clean architecture and strict dependency directions.
- Do not add TODOs, placeholders, fake delays, mock production data, or suppressed analyzer diagnostics.
- Preserve null safety and Dart strict casts/inference.
- Dispose controllers, subscriptions, timers, and cancel tokens.
- Use Dio interceptors for auth refresh, retry, and ETag caching.
- Use MangaDex directly for public catalog content; use FastAPI for Google-authenticated profile, reading progress, history, and bookmarks.
- Keep OAuth client IDs, JWT signing keys, and database URLs in environment configuration; configure PostgreSQL for deployment.
- Keep UI free of AdMob, analytics SDK, and direct network imports.
- Never commit secrets or environment files.
