from fastapi import APIRouter, Depends

from auth import pracownik, tylko_nauczyciel, zakres, zalogowany
from database import get_connection, query
from schemas import AnulowanieOceny, KorektaOceny, NowaOcena

router = APIRouter(tags=["oceny"])


@router.get("/zapisy")
def zapisy(id_ucznia: int | None = None, id_nauczyciela: int | None = None,
           uzytkownik=Depends(zalogowany), connection=Depends(get_connection)):
    filtry = zakres(uzytkownik, id_ucznia, id_nauczyciela)
    sql = """
        SELECT * FROM v_zapisy
        WHERE (:id_ucznia IS NULL OR id_ucznia = :id_ucznia)
          AND (:id_nauczyciela IS NULL OR id_nauczyciela = :id_nauczyciela)
        ORDER BY semestr, przedmiot, id_ucznia
    """
    return query(connection, sql, **filtry)


@router.get("/oceny")
def oceny(id_ucznia: int | None = None, id_nauczyciela: int | None = None,
          uzytkownik=Depends(zalogowany), connection=Depends(get_connection)):
    filtry = zakres(uzytkownik, id_ucznia, id_nauczyciela)
    sql = """
        SELECT * FROM v_oceny
        WHERE (:id_ucznia IS NULL OR id_ucznia = :id_ucznia)
          AND (:id_nauczyciela IS NULL OR id_nauczyciela = :id_nauczyciela)
        ORDER BY data_wystawienia DESC, id DESC
    """
    return query(connection, sql, **filtry)


@router.get("/srednie")
def srednie(id_ucznia: int | None = None, id_nauczyciela: int | None = None,
            uzytkownik=Depends(zalogowany), connection=Depends(get_connection)):
    filtry = zakres(uzytkownik, id_ucznia, id_nauczyciela)
    sql = """
        SELECT * FROM v_srednie
        WHERE (:id_ucznia IS NULL OR id_ucznia = :id_ucznia)
          AND (:id_nauczyciela IS NULL OR id_nauczyciela = :id_nauczyciela)
        ORDER BY semestr, przedmiot, id_ucznia
    """
    return query(connection, sql, **filtry)


@router.post("/oceny", status_code=201)
def wystaw(ocena: NowaOcena, nauczyciel=Depends(tylko_nauczyciel),
           connection=Depends(get_connection)):
    with connection.cursor() as cursor:
        id_oceny = cursor.var(int)
        cursor.callproc("wystaw_ocene", [
            ocena.id_zapisu,
            ocena.wartosc,
            ocena.waga,
            ocena.opis,
            ocena.id_zaklecia,
            nauczyciel["id"],
            id_oceny,
        ])
    # srednie przeliczyl juz trigger trg_ocena_srednia
    connection.commit()
    return {"id_oceny": id_oceny.getvalue()}


@router.put("/oceny/{id_oceny}")
def koryguj(id_oceny: int, korekta: KorektaOceny, nauczyciel=Depends(tylko_nauczyciel),
            connection=Depends(get_connection)):
    with connection.cursor() as cursor:
        cursor.callproc("pkg_szkola.koryguj_ocene", [
            id_oceny,
            korekta.nowa_wartosc,
            korekta.powod,
            nauczyciel["id"],
        ])
    connection.commit()
    return {"id_oceny": id_oceny}


@router.post("/oceny/{id_oceny}/anuluj")
def anuluj(id_oceny: int, dane: AnulowanieOceny, nauczyciel=Depends(tylko_nauczyciel),
           connection=Depends(get_connection)):
    with connection.cursor() as cursor:
        cursor.callproc("pkg_szkola.anuluj_ocene", [id_oceny, dane.powod, nauczyciel["id"]])
    connection.commit()
    return {"id_oceny": id_oceny}


@router.get("/oceny/{id_oceny}/historia", dependencies=[Depends(pracownik)])
def historia(id_oceny: int, connection=Depends(get_connection)):
    sql = "SELECT * FROM v_audyt WHERE id_oceny = :id_oceny ORDER BY id"
    return query(connection, sql, id_oceny=id_oceny)
