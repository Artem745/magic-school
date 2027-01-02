import logging

import oracledb
from fastapi import Request
from fastapi.responses import JSONResponse

# kod bledu Oracle -> status HTTP
STATUS = {
    # nasze bledy z RAISE_APPLICATION_ERROR
    20001: 404,  # nie ma domu
    20002: 409,  # uczen juz istnieje
    20003: 404,  # nie ma zapisu
    20004: 403,  # nauczyciel nie prowadzi przedmiotu
    20005: 422,  # zla ocena lub waga
    20006: 404,  # nie ma kategorii
    20007: 404,  # nie ma przedmiotu
    20008: 404,  # nie ma zaklecia bazowego
    20009: 409,  # zaklecie juz istnieje
    20010: 404,  # nie ma ucznia
    20011: 404,  # nie ma oceny
    20012: 422,  # brak powodu
    20013: 404,  # nie ma semestru
    20030: 409,  # semestr zamkniety
    20031: 409,  # zakazana zmiana oceny
    20032: 409,  # nie mozna otworzyc semestru
    20033: 422,  # data spoza semestru
    20014: 422,  # zaklecie z innego przedmiotu
    # logowanie (07_logowanie.sql)
    20050: 400,  # zly e-mail lub haslo (401 zostaje dla braku tokena)
    20051: 422,  # zla dlugosc hasla
    20052: 404,  # nie ma uzytkownika
    20053: 409,  # haslo juz ustawione
    20054: 403,  # tylko administrator
    # bledy samego Oracle (ograniczenia tabel)
    1: 409,      # duplikat
    1400: 422,   # brak wymaganej wartosci
    1438: 422,   # za duza liczba
    2290: 422,   # zlamany CHECK
    2291: 422,   # nie ma powiazanego rekordu
    12899: 422,  # za dlugi tekst
}


def database_error_handler(request: Request, exc: oracledb.DatabaseError):
    error = exc.args[0]
    status = STATUS.get(error.code)

    if status is None:
        logging.error("Blad bazy danych: %s", error.message)
        return JSONResponse(status_code=500, content={"detail": "Blad bazy danych"})

    # "ORA-20001: Nie ma domu...\nORA-06512: ..." -> "Nie ma domu..."
    message = error.message.split("\n")[0].split(": ", 1)[-1]
    return JSONResponse(status_code=status, content={"detail": message, "code": error.code})
