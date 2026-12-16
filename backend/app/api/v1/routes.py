from fastapi import APIRouter, Query

from app.schemas.comic import Chapter, ChapterSummary, Comic
from app.schemas.common import Envelope, ErrorDetail, Meta

router = APIRouter(prefix="/api/v1")


@router.get("/healthz")
async def healthz() -> dict[str, str]:
    return {"status": "ok"}


@router.get("/comics", response_model=Envelope[list[Comic]])
async def list_comics(
    page: int = Query(default=1, ge=1),
    per_page: int = Query(default=24, ge=1, le=100),
) -> Envelope[list[Comic]]:
    return Envelope(
        success=True,
        data=[],
        meta=Meta(page=page, per_page=per_page, total=0, has_next=False),
    )


@router.get("/comics/{comic_id}", response_model=Envelope[Comic])
async def get_comic(comic_id: str) -> Envelope[Comic | None]:
    return Envelope(
        success=False,
        data=None,
        error=ErrorDetail(
            code="NOT_FOUND",
            message=f"Comic '{comic_id}' was not found.",
        ),
    )


@router.get("/chapters/{chapter_id}", response_model=Envelope[Chapter])
async def get_chapter(chapter_id: str) -> Envelope[Chapter | None]:
    return Envelope(
        success=False,
        data=None,
        error=ErrorDetail(
            code="NOT_FOUND",
            message=f"Chapter '{chapter_id}' was not found.",
        ),
    )


@router.get(
    "/comics/{comic_id}/chapters",
    response_model=Envelope[list[ChapterSummary]],
)
async def list_chapters(
    comic_id: str,
    page: int = Query(default=1, ge=1),
    per_page: int = Query(default=100, ge=1, le=100),
) -> Envelope[list[ChapterSummary]]:
    del comic_id, page, per_page
    return Envelope(
        success=True,
        data=[],
        meta=Meta(page=1, per_page=100, total=0, has_next=False),
    )
