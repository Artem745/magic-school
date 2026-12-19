from fastapi import Depends, FastAPI, HTTPException

from auth import get_current_user
from db import get_conn, query

app = FastAPI(title="Szkola Magii API")


@app.get("/api/health")
def health(conn=Depends(get_conn)):
    return query(conn, "SELECT 1 AS ok FROM dual")


@app.get("/api/uzytkownicy")
def uzytkownicy(conn=Depends(get_conn)):
    return query(conn, "SELECT rola, id, nazwa FROM v_uzytkownicy ORDER BY rola DESC, nazwa")


@app.get("/api/przedmioty")
def przedmioty(conn=Depends(get_conn)):
    return query(conn, "SELECT id, kod, nazwa, rok_nauki, opis, nauczyciel FROM v_przedmioty ORDER BY rok_nauki, nazwa")


@app.get("/api/nauczyciele")
def nauczyciele(conn=Depends(get_conn)):
    return query(conn, "SELECT id, imie, nazwisko, tytul, opiekun_domu, przedmioty FROM v_nauczyciele ORDER BY nazwisko, imie")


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