"""Testy dzialaja na prawdziwej bazie z danymi i haslami testowymi."""
import pytest
from fastapi.testclient import TestClient

from main import app

HASLA = {"uczen": "Uczen2026!", "nauczyciel": "Nauczyciel2026!", "administrator": "Admin2026!"}


@pytest.fixture(scope="session")
def client():
    with TestClient(app) as test_client:
        yield test_client


def zaloguj(client, login, rola):
    odpowiedz = client.post("/logowanie", json={
        "email": f"{login}@szkola-magii.test", "haslo": HASLA[rola]})
    assert odpowiedz.status_code == 200, odpowiedz.text
    dane = odpowiedz.json()
    dane["naglowki"] = {"Authorization": f"Bearer {dane['token']}"}
    return dane


@pytest.fixture(scope="session")
def harry(client):
    return zaloguj(client, "harry.potter", "uczen")


@pytest.fixture(scope="session")
def admin(client):
    return zaloguj(client, "admin", "administrator")


@pytest.fixture(scope="session")
def umbridge(client):
    return zaloguj(client, "d.umbridge", "nauczyciel")


@pytest.fixture(scope="session")
def nauczyciele_harrego(client, umbridge):
    """Trzej nauczyciele, ktorzy ucza Harry'ego w otwartym semestrze."""
    return [umbridge,
            zaloguj(client, "m.mcgonagall", "nauczyciel"),
            zaloguj(client, "s.snape", "nauczyciel")]


@pytest.fixture
def wystaw(client):
    """Wystawia oceny, a po tescie je anuluje."""
    wystawione = []

    def _wystaw(nauczyciel, zapis, wartosc):
        odpowiedz = client.post("/oceny", headers=nauczyciel["naglowki"], json={
            "id_zapisu": zapis["id"], "wartosc": wartosc, "waga": 5})
        assert odpowiedz.status_code == 201, odpowiedz.text
        wystawione.append((odpowiedz.json()["id_oceny"], nauczyciel))

    yield _wystaw

    for id_oceny, nauczyciel in wystawione:
        client.post(f"/oceny/{id_oceny}/anuluj", headers=nauczyciel["naglowki"],
                    json={"powod": "test"})
