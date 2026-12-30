from fastapi import APIRouter, Depends, HTTPException

from auth import pracownik, swoj_lub_pracownik, tylko_administrator
from database import get_connection, query
from schemas import NowyUczen

router = APIRouter(prefix="/uczniowie", tags=["uczniowie"])


@router.get("", dependencies=[Depends(pracownik)])
def lista(dom: str | None = None, connection=Depends(get_connection)):
    sql = """
        SELECT * FROM v_uczniowie
        WHERE (:dom IS NULL OR dom = :dom)
        ORDER BY nazwisko, imie
    """
    return query(connection, sql, dom=dom)


# musi byc przed /{id_ucznia}, inaczej "zagrozeni" byloby traktowane jako id
@router.get("/zagrozeni", dependencies=[Depends(pracownik)])
def zagrozeni(connection=Depends(get_connection)):
    return query(connection, "SELECT * FROM v_zagrozeni ORDER BY srednia_ogolna, nazwisko")


@router.get("/{id_ucznia}", dependencies=[Depends(swoj_lub_pracownik)])
def jeden(id_ucznia: int, connection=Depends(get_connection)):
    rows = query(connection, "SELECT * FROM v_uczniowie WHERE id = :id_ucznia", id_ucznia=id_ucznia)
    if not rows:
        raise HTTPException(status_code=404, detail="Nie ma takiego ucznia")
    return rows[0]


@router.get("/{id_ucznia}/zagrozenie", dependencies=[Depends(swoj_lub_pracownik)])
def zagrozenie(id_ucznia: int, connection=Depends(get_connection)):
    with connection.cursor() as cursor:
        wynik = cursor.callfunc("pkg_szkola.czy_zagrozony", str, [id_ucznia])
    return {"id_ucznia": id_ucznia, "zagrozony": wynik == "T"}


@router.post("", status_code=201, dependencies=[Depends(tylko_administrator)])
def dodaj(uczen: NowyUczen, connection=Depends(get_connection)):
    with connection.cursor() as cursor:
        id_ucznia = cursor.var(int)  # parametr OUT procedury
        cursor.callproc("dodaj_ucznia", [
            uczen.imie,
            uczen.nazwisko,
            uczen.data_urodzenia,
            uczen.rok_nauki,
            uczen.nazwa_domu,
            uczen.email,
            id_ucznia,
        ])
        if uczen.haslo is not None:
            # to ta sama transakcja: zle haslo = uczen tez nie zostanie dodany
            cursor.callproc("pkg_logowanie.ustaw_haslo", ["uczen", id_ucznia.getvalue(), uczen.haslo])
    connection.commit()
    return {"id_ucznia": id_ucznia.getvalue()}
