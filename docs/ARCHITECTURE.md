# MangaReader Architecture

## System Overview

MangaReader is a feature-first Flutter application backed by a versioned FastAPI REST API.
The mobile client follows clean architecture:

- `presentation` owns Riverpod notifiers and widgets.
- `domain` contains pure-Dart entities, repository contracts, and use cases.
- `data` maps DTOs and delegates to remote/local data sources.
- `core` provides cross-cutting networking, storage, services, themes, and reusable widgets.

Presentation depends on domain and core widgets. Data depends on domain and core infrastructure.
Domain has no Flutter, Dio, Drift, or platform SDK imports.

## Data Flow

```text
Widget -> Notifier -> Use Case -> Repository -> Data Source
                                      |             |
                                      |             +-> Dio / REST
                                      +-> Drift cache
```

## API Contract

All API responses use:

```json
{
  "success": true,
  "data": {},
  "meta": {
    "page": 1,
    "per_page": 24,
    "total": 480,
    "has_next": true
  },
  "error": null
}
```

Core routes:

- `GET /api/v1/comics`
- `GET /api/v1/comics/{comic_id}`
- `GET /api/v1/comics/{comic_id}/chapters`
- `GET /api/v1/chapters/{chapter_id}`
- `GET /api/v1/search?q=...`
- `GET /api/v1/genres`
- `POST /api/v1/auth/refresh`

## Drift Tables

- `comics`: `id`, `title`, `coverUrl`, `status`, `rating`, `updatedAt`, metadata JSON, primary key `id`, index `(status, updatedAt)`.
- `chapters`: `id`, `comicId`, `number`, `title`, `publishedAt`, `pageUrls` JSON, primary key `id`, index `(comicId, number)`.
- `readingProgress`: `comicId`, `chapterId`, `pageIndex`, `scrollOffset`, `updatedAt`, primary key `chapterId`.
- `bookmarks`: `comicId`, `createdAt`, primary key `comicId`, index `(createdAt)`.
- `downloadJobs`: `id`, `comicId`, `chapterId`, `status`, `downloadedBytes`, `totalBytes`, `error`, `updatedAt`, unique index `(chapterId)`.
- `searchHistory`: `query`, `searchedAt`, primary key `query`.

## Offline and Download Strategy

Download jobs persist in Drift. Each downloaded page is written to a sandbox-relative chapter directory,
verified as non-zero length, and only then promoted to completed state. Corrupt or partial files remain
under `.tmp` and are cleaned before retry.

## Reading Engine

Vertical mode uses a lazy `ListView.builder`. Horizontal mode uses `PageView` with optional RTL.
The active index prefetches a bounded 3-page window and caps concurrent image downloads at three.
Decoded image cache width is derived from the device pixel ratio and viewport width.

## Milestones

1. M1 Foundation: environment, themes, routing, failures, Dio, secure storage, and Drift.
2. M2 Discovery: paginated discovery, search, facets, cache, and empty/error states.
3. M3 Detail/Library: comic detail, bookmarks, chapters, and progress.
4. M4 Reader: vertical/horizontal reading, HUD, zoom, prefetch, and progress persistence.
5. M5 Downloads: persistent queue, pause/resume/retry/cancel/delete, and offline resolution.
6. M6 Production Hardening: CI, telemetry, ads isolation, security audit, and release checks.
