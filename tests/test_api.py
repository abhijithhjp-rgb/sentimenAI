
from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)


def test_health_endpoint():
    response = client.get("/api/health")

    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


def test_analyze_endpoint(monkeypatch):
    def mock_analyze(text):
        return {
            "sentiment": "POSITIVE",
            "confidence": 0.98,
            "model": "test-model"
        }

    monkeypatch.setattr("app.main.analyze", mock_analyze)

    response = client.post(
        "/api/analyze",
        json={"text": "I love this product"}
    )

    assert response.status_code == 200

    data = response.json()

    assert data["sentiment"] == "POSITIVE"
    assert data["confidence"] == 0.98
    assert data["model"] == "test-model"


def test_empty_text_validation():
    response = client.post(
        "/api/analyze",
        json={"text": "   "}
    )

    assert response.status_code == 422


def test_missing_text():
    response = client.post(
        "/api/analyze",
        json={}
    )

    assert response.status_code == 422
