"""Testy zapisuja dane: zostaja anulowane oceny i wpisy w audycie."""
import pytest

from conftest import HASLA


def zapis(client, nauczyciel, status, id_ucznia=None):
    params = {} if id_ucznia is None else {"id_ucznia": id_ucznia}
    zapisy = client.get("/zapisy", params=params, headers=nauczyciel["naglowki"]).json()
    return next(z for z in zapisy if z["status_semestru"] == status)


def srednia(client, nauczyciel, z):
    wiersze = client.get("/srednie", params={"id_ucznia": z["id_ucznia"]},
                         headers=nauczyciel["naglowki"]).json()
    return next(w["srednia"] for w in wiersze
                if w["przedmiot"] == z["przedmiot"] and w["semestr"] == z["semestr"])


def test_zle_haslo(client):
    odpowiedz = client.post("/logowanie", json={
        "email": "harry.potter@szkola-magii.test", "haslo": "zle-haslo"})
    assert odpowiedz.status_code == 400
    assert odpowiedz.json()["code"] == 20050


def test_bez_tokena(client):
    assert client.get("/oceny").status_code == 401


def test_uczen_widzi_tylko_siebie(client, harry):
    oceny = client.get("/oceny", params={"id_ucznia": harry["id"] + 1},
                       headers=harry["naglowki"]).json()
    assert oceny and all(o["id_ucznia"] == harry["id"] for o in oceny)
    assert client.get(f"/uczniowie/{harry['id'] + 1}",
                      headers=harry["naglowki"]).status_code == 403


def test_uczen_nie_wystawia_ocen(client, harry):
    odpowiedz = client.post("/oceny", headers=harry["naglowki"],
                            json={"id_zapisu": 1, "wartosc": 6})
    assert odpowiedz.status_code == 403


def test_srednia_po_wystawieniu_oceny(client, harry, umbridge, wystaw):
    z = zapis(client, umbridge, "OTWARTY", harry["id"])
    wystaw(umbridge, z, 6)

    oceny = [o for o in client.get("/oceny", params={"id_ucznia": harry["id"]},
                                   headers=umbridge["naglowki"]).json()
             if o["semestr"] == z["semestr"]]
    oczekiwana = sum(o["wartosc"] * o["waga"] for o in oceny) / sum(o["waga"] for o in oceny)
    assert srednia(client, umbridge, z) == pytest.approx(oczekiwana, abs=0.01)


def test_uczen_staje_sie_zagrozony(client, harry, nauczyciele_harrego, wystaw):
    # trzy jedynki z waga 5 na kazdym przedmiocie daja srednia ponizej 3
    for nauczyciel in nauczyciele_harrego:
        z = zapis(client, nauczyciel, "OTWARTY", harry["id"])
        for _ in range(3):
            wystaw(nauczyciel, z, 1)

    wynik = client.get(f"/uczniowie/{harry['id']}/zagrozenie", headers=harry["naglowki"]).json()
    assert wynik["zagrozony"] is True


def test_zagrozenie_nieznany_uczen(client, admin):
    assert client.get("/uczniowie/999999/zagrozenie",
                      headers=admin["naglowki"]).status_code == 404


@pytest.mark.parametrize("status, wartosc, kod_http", [
    ("ZAMKNIETY", 5, 409),  # semestr zamkniety
    ("OTWARTY", 7, 422),    # ocena poza zakresem
])
def test_bledna_ocena(client, umbridge, status, wartosc, kod_http):
    z = zapis(client, umbridge, status)
    odpowiedz = client.post("/oceny", headers=umbridge["naglowki"],
                            json={"id_zapisu": z["id"], "wartosc": wartosc})
    assert odpowiedz.status_code == kod_http


def test_obcy_przedmiot(client, umbridge, nauczyciele_harrego):
    z = zapis(client, nauczyciele_harrego[1], "OTWARTY")  # przedmiot McGonagall
    odpowiedz = client.post("/oceny", headers=umbridge["naglowki"],
                            json={"id_zapisu": z["id"], "wartosc": 5})
    assert odpowiedz.status_code == 403


def test_zmiana_hasla(client, harry):
    def zmien(stare, nowe):
        return client.post("/haslo/zmiana", headers=harry["naglowki"],
                           json={"stare_haslo": stare, "nowe_haslo": nowe})

    assert zmien(HASLA["uczen"], "abc").status_code == 422  # za krotkie
    assert zmien(HASLA["uczen"], "NoweHaslo2026!").status_code == 200
    assert zmien("NoweHaslo2026!", HASLA["uczen"]).status_code == 200  # przywrocenie


def test_reset_hasla_tylko_dla_admina(client, umbridge, harry):
    odpowiedz = client.post("/haslo/reset", headers=umbridge["naglowki"], json={
        "rola": "uczen", "id": harry["id"], "nowe_haslo": "Cokolwiek2026!"})
    assert odpowiedz.status_code == 403
