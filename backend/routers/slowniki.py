"""Listy pomocnicze (do list rozwijanych i przegladania)."""
from fastapi import APIRouter, Depends

from auth import tylko_administrator, zalogowany
from database import get_connection, query

router = APIRouter(tags=["slowniki"], dependencies=[Depends(zalogowany)])


@router.get("/uzytkownicy", dependencies=[Depends(tylko_administrator)])
def uzytkownicy(connection=Depends(get_connection)):
    return query(connection, "SELECT * FROM v_uzytkownicy ORDER BY rola, nazwa")


@router.get("/domy")
def domy(connection=Depends(get_connection)):
    return query(connection, "SELECT * FROM v_domy ORDER BY nazwa")


@router.get("/nauczyciele")
def nauczyciele(connection=Depends(get_connection)):
    return query(connection, "SELECT * FROM v_nauczyciele ORDER BY nazwisko, imie")


@router.get("/przedmioty")
def przedmioty(id_nauczyciela: int | None = None, connection=Depends(get_connection)):
    # gdy parametr nie jest podany (NULL), warunek przepuszcza wszystko
    sql = """
        SELECT * FROM v_przedmioty
        WHERE (:id_nauczyciela IS NULL OR id_nauczyciela = :id_nauczyciela)
        ORDER BY rok_nauki, nazwa
    """
    return query(connection, sql, id_nauczyciela=id_nauczyciela)


@router.get("/kategorie")
def kategorie(connection=Depends(get_connection)):
    return query(connection, "SELECT * FROM v_kategorie ORDER BY kategoria")
