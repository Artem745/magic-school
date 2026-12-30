"""Raporty, zamykanie semestru i import ocen."""
from fastapi import APIRouter, Depends

from auth import pracownik, tylko_administrator, zalogowany
from database import enable_output, fetch_all, get_connection, query, read_output
from schemas import WierszImportu

router = APIRouter()


@router.get("/raporty/domy/{nazwa_domu}", tags=["raporty"], dependencies=[Depends(pracownik)])
def raport_domu(nazwa_domu: str, connection=Depends(get_connection)):
    with connection.cursor() as cursor, connection.cursor() as wynik:
        # procedura otwiera kursor "wynik" (SYS_REFCURSOR)
        cursor.callproc("raport_domu", [nazwa_domu, wynik])
        return fetch_all(wynik)


@router.get("/raporty/srednie", tags=["raporty"], dependencies=[Depends(pracownik)])
def raport_srednich(connection=Depends(get_connection)):
    with connection.cursor() as cursor:
        enable_output(cursor)
        cursor.callproc("pkg_szkola.raport_srednich")
        return {"linie": read_output(cursor)}


@router.get("/semestry", tags=["semestry"], dependencies=[Depends(zalogowany)])
def semestry(connection=Depends(get_connection)):
    return query(connection, "SELECT * FROM v_semestry ORDER BY data_od")


@router.post("/semestry/{id_semestru}/zamknij", tags=["semestry"],
             dependencies=[Depends(tylko_administrator)])
def zamknij_semestr(id_semestru: int, connection=Depends(get_connection)):
    with connection.cursor() as cursor:
        enable_output(cursor)
        cursor.callproc("pkg_szkola.zamknij_semestr", [id_semestru])
        linie = read_output(cursor)
    connection.commit()
    return {"linie": linie}


# wiersze trafiaja do tabeli tymczasowej OCENA_IMPORT, oceny sprawdza dopiero import_ocen
@router.post("/import-ocen/wiersze", status_code=201, tags=["import"],
             dependencies=[Depends(tylko_administrator)])
def dodaj_wiersze(wiersze: list[WierszImportu], connection=Depends(get_connection)):
    sql = """
        INSERT INTO ocena_import (id_zapisu, wartosc, data_wystawienia)
        VALUES (:id_zapisu, :wartosc, :data_wystawienia)
    """
    if wiersze:
        with connection.cursor() as cursor:
            cursor.executemany(sql, [wiersz.model_dump() for wiersz in wiersze])
        connection.commit()
    return {"dodano": len(wiersze)}


@router.post("/import-ocen", tags=["import"],
             dependencies=[Depends(tylko_administrator)])
def import_ocen(connection=Depends(get_connection)):
    with connection.cursor() as cursor:
        zaimportowano = cursor.var(int)
        enable_output(cursor)
        cursor.callproc("import_ocen", [zaimportowano])
        linie = read_output(cursor)
    connection.commit()
    return {"zaimportowano": zaimportowano.getvalue(), "linie": linie}


@router.get("/import-ocen/bledy", tags=["import"],
             dependencies=[Depends(tylko_administrator)])
def bledy_importu(connection=Depends(get_connection)):
    return query(connection, "SELECT * FROM v_bledy_importu ORDER BY id")
