from collections.abc import Iterator
from types import SimpleNamespace

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool

from app.core import security
from app.core.database import Base, get_db
from app.main import app


@pytest.fixture
def client() -> Iterator[TestClient]:
    test_engine = create_engine(
        "sqlite://",
        connect_args={"check_same_thread": False},
        poolclass=StaticPool,
    )
    Base.metadata.create_all(bind=test_engine)
    test_session = sessionmaker(bind=test_engine, expire_on_commit=False)

    def override_get_db():
        with test_session() as session:
            yield session

    app.dependency_overrides[get_db] = override_get_db
    with TestClient(app) as test_client:
        yield test_client
    app.dependency_overrides.clear()
    Base.metadata.drop_all(bind=test_engine)
    test_engine.dispose()


def _login(
    client: TestClient,
    monkeypatch: pytest.MonkeyPatch,
) -> str:
    monkeypatch.setattr(
        "app.api.v1.account_routes.verify_google_identity",
        lambda _: {
            "sub": "google-user-1",
            "email": "reader@example.com",
            "email_verified": True,
            "name": "Reader",
            "picture": "https://example.com/avatar.png",
        },
    )
    monkeypatch.setattr(
        security,
        "get_settings",
        lambda: SimpleNamespace(
            jwt_secret="t" * 48,
            jwt_issuer="mangareader-api",
            access_token_expire_minutes=60,
        ),
    )
    response = client.post(
        "/api/v1/auth/google",
        json={"id_token": "x" * 128},
    )
    assert response.status_code == 200
    return response.json()["data"]["access_token"]


def test_google_login_syncs_progress_and_bookmarks(
    client: TestClient,
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    token = _login(client, monkeypatch)
    headers = {"Authorization": f"Bearer {token}"}

    profile = client.get("/api/v1/users/me", headers=headers)
    assert profile.status_code == 200
    assert profile.json()["data"]["email"] == "reader@example.com"

    progress_payload = {
        "manga_id": "manga-1",
        "manga_title": "Example manga",
        "cover_url": "https://uploads.mangadex.org/covers/manga-1/a.jpg",
        "chapter_number": "12",
        "page_index": 3,
        "scroll_offset": 0,
    }
    first_save = client.put(
        "/api/v1/users/me/progress/chapter-1",
        headers=headers,
        json=progress_payload,
    )
    assert first_save.status_code == 200
    progress_payload["page_index"] = 8
    second_save = client.put(
        "/api/v1/users/me/progress/chapter-1",
        headers=headers,
        json=progress_payload,
    )
    assert second_save.status_code == 200

    history = client.get("/api/v1/users/me/history", headers=headers)
    assert history.status_code == 200
    assert len(history.json()["data"]) == 1
    assert history.json()["data"][0]["page_index"] == 8

    bookmark = client.put(
        "/api/v1/users/me/bookmarks/manga-1",
        headers=headers,
        json={
            "manga_title": "Example manga",
            "cover_url": "https://uploads.mangadex.org/covers/manga-1/a.jpg",
        },
    )
    assert bookmark.status_code == 200
    bookmarks = client.get("/api/v1/users/me/bookmarks", headers=headers)
    assert bookmarks.status_code == 200
    assert bookmarks.json()["data"][0]["manga_id"] == "manga-1"

    monkeypatch.setattr(
        "app.api.v1.account_routes.verify_google_identity",
        lambda _: {
            "sub": "google-user-2",
            "email": "second-reader@example.com",
            "email_verified": True,
            "name": "Second Reader",
        },
    )
    second_login = client.post(
        "/api/v1/auth/google",
        json={"id_token": "y" * 128},
    )
    second_headers = {
        "Authorization": f"Bearer {second_login.json()['data']['access_token']}"
    }
    second_history = client.get(
        "/api/v1/users/me/history",
        headers=second_headers,
    )
    second_bookmarks = client.get(
        "/api/v1/users/me/bookmarks",
        headers=second_headers,
    )
    assert second_history.json()["data"] == []
    assert second_bookmarks.json()["data"] == []


def test_account_data_requires_authentication(client: TestClient) -> None:
    response = client.get("/api/v1/users/me/history")
    assert response.status_code == 401
    assert response.json()["error"]["code"] == "UNAUTHORIZED"
