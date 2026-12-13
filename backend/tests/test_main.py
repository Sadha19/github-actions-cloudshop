from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)


def test_health():
    r = client.get("/health")
    assert r.status_code == 200
    assert r.json() == {"status": "ok"}


def test_list_products():
    r = client.get("/api/products")
    assert r.status_code == 200
    assert len(r.json()) >= 1


def test_get_product():
    r = client.get("/api/products/1")
    assert r.status_code == 200
    assert r.json()["id"] == 1


def test_get_product_not_found():
    assert client.get("/api/products/999").status_code == 404


def test_metrics_exposed():
    client.get("/health")
    r = client.get("/metrics")
    assert r.status_code == 200
    assert "http_requests_total" in r.text
