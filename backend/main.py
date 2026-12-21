from datetime import date, datetime, time

from fastapi import Depends, FastAPI, HTTPException
from pydantic import BaseModel

from auth import get_current_user, tylko_nauczyciel
from db import call_cursor, call_proc, get_conn, query

app = FastAPI(title="Szkola Magii API")


class NowyUczen(BaseModel):
    imie: str
    nazwisko: str
    data_urodzenia: date | None = None
    rok_nauki: int
    dom: str
    email: str


class NowaOcena(BaseModel):
    id_zapisu: int
    wartosc: float
    waga: int = 1
    opis: str | None = None
    id_zaklecia: int | None = None


class NoweZaklecie(BaseModel):
    nazwa: str
    inkantacja: str | None = None
    poziom_trudnosci: int
    nazwa_bazowego: str | None = None
    kategoria: str
    kod_przedmiotu: str


@app.get("/api/health")
def health(conn=Depends(get_conn)):
    return query(conn, "SELECT 1 AS ok FROM dual")


# odczyt

@app.get("/api/uzytkownicy")
def uzytkownicy(conn=Depends(get_conn)):
    return query(conn, "SELECT rola, id, nazwa FROM v_uzytkownicy ORDER BY rola DESC, nazwa")


@app.get("/api/przedmioty")
def przedmioty(conn=Depends(get_conn)):
    return query(conn, "SELECT id, kod, nazwa, rok_nauki, opis, nauczyciel, id_nauczyciela FROM v_przedmioty ORDER BY rok_nauki, nazwa")


@app.get("/api/nauczyciele")
def nauczyciele(conn=Depends(get_conn)):
    return query(conn, "SELECT id, imie, nazwisko, tytul, opiekun_domu, przedmioty FROM v_nauczyciele ORDER BY nazwisko, imie")


@app.get("/api/zaklecia")
def zaklecia(conn=Depends(get_conn)):
    return query(conn, "SELECT id, nazwa, inkantacja, poziom_trudnosci, bazowe, kategoria, id_przedmiotu, przedmiot FROM v_zaklecia ORDER BY poziom_trudnosci, nazwa")


@app.get("/api/kategorie")
def kategorie(conn=Depends(get_conn)):
    return [r["kategoria"] for r in query(conn, "SELECT kategoria FROM v_kategorie ORDER BY kategoria")]


@app.get("/api/uczniowie")
def uczniowie(conn=Depends(get_conn), user=Depends(get_current_user)):
    return query(conn, "SELECT id, imie, nazwisko, rok_nauki, dom FROM v_uczniowie ORDER BY nazwisko, imie")


@app.get("/api/uczniowie/{id_ucznia}/dzienniczek")
def dzienniczek(id_ucznia: int, conn=Depends(get_conn), user=Depends(get_current_user)):
    # uczen widzi tylko siebie
    if user["rola"] == "uczen" and user["id"] != id_ucznia:
        raise HTTPException(403, "To nie jest Twoj dzienniczek")

    uczen = query(conn, "SELECT imie, nazwisko, dom, srednia_ogolna FROM v_uczniowie WHERE id = :id",
                  {"id": id_ucznia})
    if not uczen:
        raise HTTPException(404, "Nie ma takiego ucznia")

    # nauczyciel widzi tylko swoje przedmioty, dla ucznia nid = None, czyli bez filtra
    nid = user["id"] if user["rola"] == "nauczyciel" else None
    params = {"id_u": id_ucznia, "nid": nid}

    oceny = query(conn, """
        SELECT id, przedmiot, semestr, wartosc, waga, opis, data_wystawienia
        FROM v_oceny
        WHERE id_ucznia = :id_u AND (:nid IS NULL OR id_nauczyciela = :nid)
        ORDER BY data_wystawienia DESC""", params)

    srednie = query(conn, """
        SELECT przedmiot, semestr, srednia
        FROM v_srednie
        WHERE id_ucznia = :id_u AND (:nid IS NULL OR id_nauczyciela = :nid)
        ORDER BY semestr, przedmiot""", params)

    return {"uczen": uczen[0], "oceny": oceny, "srednie": srednie}


@app.get("/api/uczniowie/{id_ucznia}/zapisy")
def zapisy(id_ucznia: int, conn=Depends(get_conn), user=Depends(tylko_nauczyciel)):
    """Przedmioty tego nauczyciela, na ktore uczen jest zapisany w otwartym semestrze."""
    return query(conn, """
        SELECT id, id_przedmiotu, przedmiot, semestr
        FROM v_zapisy
        WHERE id_ucznia = :id_u AND id_nauczyciela = :nid AND status_semestru = 'OTWARTY'
        ORDER BY przedmiot""", {"id_u": id_ucznia, "nid": user["id"]})


@app.get("/api/domy/{nazwa}/raport")
def raport_domu(nazwa: str, conn=Depends(get_conn), user=Depends(get_current_user)):
    return call_cursor(conn, "raport_domu", [nazwa])


# zapis

@app.post("/api/uczniowie", status_code=201)
def dodaj_ucznia(dane: NowyUczen, conn=Depends(get_conn), user=Depends(tylko_nauczyciel)):
    urodzony = datetime.combine(dane.data_urodzenia, time()) if dane.data_urodzenia else None
    nowe_id = call_proc(conn, "dodaj_ucznia",
                        [dane.imie, dane.nazwisko, urodzony, dane.rok_nauki, dane.dom, dane.email],
                        out_type=int)
    return {"id": nowe_id}


@app.post("/api/oceny", status_code=201)
def wystaw_ocene(dane: NowaOcena, conn=Depends(get_conn), user=Depends(tylko_nauczyciel)):
    nowe_id = call_proc(conn, "wystaw_ocene",
                        [dane.id_zapisu, dane.wartosc, dane.waga, dane.opis or None,
                         dane.id_zaklecia, user["id"]],
                        out_type=int)
    return {"id": nowe_id}


@app.post("/api/zaklecia", status_code=201)
def zapisz_zaklecie(dane: NoweZaklecie, conn=Depends(get_conn), user=Depends(tylko_nauczyciel)):
    nowe_id = call_proc(conn, "zapisz_zaklecie",
                        [dane.nazwa, dane.inkantacja or None, dane.poziom_trudnosci,
                         dane.nazwa_bazowego or None, dane.kategoria, dane.kod_przedmiotu,
                         user["id"]],
                        out_type=int)
    return {"id": nowe_id}
