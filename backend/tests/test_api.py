from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)


def test_healthz() -> None:
    response = client.get("/api/v1/healthz")
    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


def test_readyz() -> None:
    response = client.get("/readyz")
    assert response.status_code == 200
    assert response.json() == {"status": "ready"}


def test_comics_empty_envelope() -> None:
    response = client.get("/api/v1/comics")
    assert response.status_code == 200
    body = response.json()
    assert body["success"] is True
    assert body["data"] == []
    assert body["meta"]["page"] == 1


def test_chapter_list_empty_envelope() -> None:
    response = client.get("/api/v1/comics/example/chapters")
    assert response.status_code == 200
    body = response.json()
    assert body["success"] is True
    assert body["data"] == []
