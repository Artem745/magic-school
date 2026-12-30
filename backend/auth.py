"""Token po zalogowaniu i sprawdzanie roli.

Haslo sprawdza baza (pkg_logowanie). Backend tylko pamieta, kto sie
zalogowal: wydaje podpisany token, ktory frontend odsyla w naglowku
Authorization: Bearer <token>
"""
import os
from datetime import datetime, timedelta, timezone

import jwt
from fastapi import Depends, HTTPException
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer

bearer = HTTPBearer(auto_error=False)


def utworz_token(uzytkownik):
    dane = {
        "rola": uzytkownik["rola"],
        "id": uzytkownik["id"],
        "nazwa": uzytkownik["nazwa"],
        "exp": datetime.now(timezone.utc) + timedelta(hours=8),
    }
    return jwt.encode(dane, os.environ["SECRET_KEY"], algorithm="HS256")


def zalogowany(naglowek: HTTPAuthorizationCredentials | None = Depends(bearer)):
    """Zwraca dane z tokena: rola, id, nazwa."""
    if naglowek is None:
        raise HTTPException(status_code=401, detail="Musisz sie zalogowac")
    try:
        # decode sprawdza podpis i date waznosci
        return jwt.decode(naglowek.credentials, os.environ["SECRET_KEY"], algorithms=["HS256"])
    except jwt.InvalidTokenError:
        raise HTTPException(status_code=401, detail="Token jest bledny lub wygasl")


def wymagaj_roli(*role):
    """Przepuszcza tylko podane role."""
    def sprawdz(uzytkownik=Depends(zalogowany)):
        if uzytkownik["rola"] not in role:
            raise HTTPException(status_code=403, detail="Brak uprawnien")
        return uzytkownik
    return sprawdz


tylko_administrator = wymagaj_roli("administrator")
tylko_nauczyciel = wymagaj_roli("nauczyciel")
pracownik = wymagaj_roli("nauczyciel", "administrator")


def swoj_lub_pracownik(id_ucznia: int, uzytkownik=Depends(zalogowany)):
    """Uczen moze ogladac tylko siebie."""
    if uzytkownik["rola"] == "uczen" and uzytkownik["id"] != id_ucznia:
        raise HTTPException(status_code=403, detail="Brak uprawnien")
    return uzytkownik


def zakres(uzytkownik, id_ucznia, id_nauczyciela):
    """Filtry dla list: uczen widzi swoje dane, nauczyciel swoje przedmioty."""
    if uzytkownik["rola"] == "uczen":
        id_ucznia = uzytkownik["id"]
    elif uzytkownik["rola"] == "nauczyciel":
        id_nauczyciela = uzytkownik["id"]
    return {"id_ucznia": id_ucznia, "id_nauczyciela": id_nauczyciela}
