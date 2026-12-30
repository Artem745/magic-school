from fastapi import APIRouter, Depends

from auth import tylko_administrator, utworz_token, zalogowany
from database import fetch_all, get_connection
from schemas import Logowanie, ResetHasla, ZmianaHasla

router = APIRouter(tags=["logowanie"])


@router.post("/logowanie")
def zaloguj(dane: Logowanie, connection=Depends(get_connection)):
    with connection.cursor() as cursor, connection.cursor() as wynik:
        # zle haslo: baza zglasza ORA-20050
        cursor.callproc("pkg_logowanie.zaloguj", [dane.email, dane.haslo, wynik])
        uzytkownik = fetch_all(wynik)[0]  # rola, id, nazwa
    return {"token": utworz_token(uzytkownik), **uzytkownik}


@router.get("/ja")
def ja(uzytkownik=Depends(zalogowany)):
    return {"rola": uzytkownik["rola"], "id": uzytkownik["id"], "nazwa": uzytkownik["nazwa"]}


@router.post("/haslo/zmiana")
def zmien_haslo(dane: ZmianaHasla, uzytkownik=Depends(zalogowany),
                connection=Depends(get_connection)):
    with connection.cursor() as cursor:
        cursor.callproc("pkg_logowanie.zmien_haslo", [
            uzytkownik["rola"], uzytkownik["id"], dane.stare_haslo, dane.nowe_haslo,
        ])
    connection.commit()
    return {"ok": True}


@router.post("/haslo/reset")
def resetuj_haslo(dane: ResetHasla, admin=Depends(tylko_administrator),
                  connection=Depends(get_connection)):
    with connection.cursor() as cursor:
        # baza sama tez sprawdza, czy to administrator
        cursor.callproc("pkg_logowanie.resetuj_haslo", [
            admin["rola"], admin["id"], dane.rola, dane.id, dane.nowe_haslo,
        ])
    connection.commit()
    return {"ok": True}
