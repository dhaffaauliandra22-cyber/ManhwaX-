from datetime import UTC, datetime

from fastapi import APIRouter, Depends, Path, Query
from sqlalchemy import select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.security import (
    create_access_token,
    get_current_user,
    verify_google_identity,
)
from app.models.user import Bookmark, ReadingProgress, User
from app.schemas.account import (
    AuthSession,
    BookmarkEntry,
    BookmarkWrite,
    GoogleLoginRequest,
    ProgressEntry,
    ProgressWrite,
    UserSummary,
)
from app.schemas.common import Envelope, Meta

router = APIRouter(prefix="/api/v1")
account_router = APIRouter(prefix="/api/v1/users/me")


@router.post("/auth/google", response_model=Envelope[AuthSession])
def google_login(
    payload: GoogleLoginRequest,
    db: Session = Depends(get_db),
) -> Envelope[AuthSession]:
    claims = verify_google_identity(payload.id_token)
    google_subject = claims["sub"]
    email = claims["email"]
    display_name = claims.get("name")
    picture = claims.get("picture")
    user = db.scalar(select(User).where(User.google_subject == google_subject))
    if user is None:
        user = User(
            google_subject=google_subject,
            email=email,
            display_name=display_name if isinstance(display_name, str) else email,
            avatar_url=picture
            if isinstance(picture, str) and picture.startswith("https://")
            else None,
        )
        db.add(user)
    else:
        user.email = email
        if isinstance(display_name, str):
            user.display_name = display_name
        user.avatar_url = (
            picture
            if isinstance(picture, str) and picture.startswith("https://")
            else None
        )

    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        user = db.scalar(select(User).where(User.google_subject == google_subject))
        if user is None:
            raise

    db.refresh(user)
    access_token, expires_in = create_access_token(user.id)
    session = AuthSession(
        access_token=access_token,
        expires_in=expires_in,
        user=UserSummary(
            id=user.id,
            email=user.email,
            display_name=user.display_name,
            avatar_url=user.avatar_url,
        ),
    )
    return Envelope(success=True, data=session)


@account_router.get("", response_model=Envelope[UserSummary])
def get_profile(
    current_user: User = Depends(get_current_user),
) -> Envelope[UserSummary]:
    return Envelope(
        success=True,
        data=UserSummary(
            id=current_user.id,
            email=current_user.email,
            display_name=current_user.display_name,
            avatar_url=current_user.avatar_url,
        ),
    )


@account_router.get("/history", response_model=Envelope[list[ProgressEntry]])
def get_history(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
    limit: int = Query(default=50, ge=1, le=100),
) -> Envelope[list[ProgressEntry]]:
    entries = db.scalars(
        select(ReadingProgress)
        .where(ReadingProgress.user_id == current_user.id)
        .order_by(ReadingProgress.updated_at.desc())
        .limit(limit)
    ).all()
    return Envelope(
        success=True,
        data=[_progress_entry(item) for item in entries],
        meta=Meta(page=1, per_page=limit, total=len(entries), has_next=False),
    )


@account_router.put(
    "/progress/{chapter_id}",
    response_model=Envelope[ProgressEntry],
)
def save_progress(
    payload: ProgressWrite,
    chapter_id: str = Path(min_length=1, max_length=64),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> Envelope[ProgressEntry]:
    entry = db.scalar(
        select(ReadingProgress).where(
            ReadingProgress.user_id == current_user.id,
            ReadingProgress.chapter_id == chapter_id,
        )
    )
    if entry is None:
        entry = ReadingProgress(
            user_id=current_user.id,
            chapter_id=chapter_id,
            manga_id=payload.manga_id,
            manga_title=payload.manga_title,
            cover_url=str(payload.cover_url) if payload.cover_url else None,
            chapter_number=payload.chapter_number,
            page_index=payload.page_index,
            scroll_offset=payload.scroll_offset,
        )
        db.add(entry)
    else:
        entry.manga_id = payload.manga_id
        entry.manga_title = payload.manga_title
        entry.cover_url = str(payload.cover_url) if payload.cover_url else None
        entry.chapter_number = payload.chapter_number
        entry.page_index = payload.page_index
        entry.scroll_offset = payload.scroll_offset
        entry.updated_at = datetime.now(UTC)

    db.commit()
    db.refresh(entry)
    return Envelope(success=True, data=_progress_entry(entry))


@account_router.delete(
    "/history/{chapter_id}", response_model=Envelope[dict[str, bool]]
)
def delete_history_entry(
    chapter_id: str = Path(min_length=1, max_length=64),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> Envelope[dict[str, bool]]:
    entry = db.scalar(
        select(ReadingProgress).where(
            ReadingProgress.user_id == current_user.id,
            ReadingProgress.chapter_id == chapter_id,
        )
    )
    if entry is not None:
        db.delete(entry)
        db.commit()
    return Envelope(success=True, data={"deleted": True})


@account_router.get("/bookmarks", response_model=Envelope[list[BookmarkEntry]])
def get_bookmarks(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
    limit: int = Query(default=100, ge=1, le=100),
) -> Envelope[list[BookmarkEntry]]:
    entries = db.scalars(
        select(Bookmark)
        .where(Bookmark.user_id == current_user.id)
        .order_by(Bookmark.created_at.desc())
        .limit(limit)
    ).all()
    return Envelope(
        success=True,
        data=[
            BookmarkEntry(
                manga_id=item.manga_id,
                manga_title=item.manga_title,
                cover_url=item.cover_url,
                created_at=item.created_at.isoformat(),
            )
            for item in entries
        ],
        meta=Meta(page=1, per_page=limit, total=len(entries), has_next=False),
    )


@account_router.put(
    "/bookmarks/{manga_id}",
    response_model=Envelope[BookmarkEntry],
)
def save_bookmark(
    payload: BookmarkWrite,
    manga_id: str = Path(min_length=1, max_length=64),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> Envelope[BookmarkEntry]:
    entry = db.scalar(
        select(Bookmark).where(
            Bookmark.user_id == current_user.id,
            Bookmark.manga_id == manga_id,
        )
    )
    if entry is None:
        entry = Bookmark(
            user_id=current_user.id,
            manga_id=manga_id,
            manga_title=payload.manga_title,
            cover_url=str(payload.cover_url) if payload.cover_url else None,
        )
        db.add(entry)
    else:
        entry.manga_title = payload.manga_title
        entry.cover_url = str(payload.cover_url) if payload.cover_url else None
    db.commit()
    db.refresh(entry)
    return Envelope(
        success=True,
        data=BookmarkEntry(
            manga_id=entry.manga_id,
            manga_title=entry.manga_title,
            cover_url=entry.cover_url,
            created_at=entry.created_at.isoformat(),
        ),
    )


@account_router.delete(
    "/bookmarks/{manga_id}",
    response_model=Envelope[dict[str, bool]],
)
def delete_bookmark(
    manga_id: str = Path(min_length=1, max_length=64),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> Envelope[dict[str, bool]]:
    entry = db.scalar(
        select(Bookmark).where(
            Bookmark.user_id == current_user.id,
            Bookmark.manga_id == manga_id,
        )
    )
    if entry is not None:
        db.delete(entry)
        db.commit()
    return Envelope(success=True, data={"deleted": True})


def _progress_entry(entry: ReadingProgress) -> ProgressEntry:
    return ProgressEntry(
        id=entry.id,
        manga_id=entry.manga_id,
        manga_title=entry.manga_title,
        cover_url=entry.cover_url,
        chapter_id=entry.chapter_id,
        chapter_number=entry.chapter_number,
        page_index=entry.page_index,
        scroll_offset=entry.scroll_offset,
        updated_at=entry.updated_at.isoformat(),
    )
