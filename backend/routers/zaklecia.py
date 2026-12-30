from fastapi import APIRouter, Depends

from auth import tylko_nauczyciel, zalogowany
from database import get_connection, query
from schemas import NoweZaklecie

router = APIRouter(prefix="/zaklecia", tags=["zaklecia"])


@router.get("", dependencies=[Depends(zalogowany)])
def lista(id_przedmiotu: int | None = None, connection=Depends(get_connection)):
    sql = """
        SELECT * FROM v_zaklecia
        WHERE (:id_przedmiotu IS NULL OR id_przedmiotu = :id_przedmiotu)
        ORDER BY nazwa
    """
    return query(connection, sql, id_przedmiotu=id_przedmiotu)


@router.post("", status_code=201)
def dodaj(zaklecie: NoweZaklecie, nauczyciel=Depends(tylko_nauczyciel),
          connection=Depends(get_connection)):
    with connection.cursor() as cursor:
        id_zaklecia = cursor.var(int)
        cursor.callproc("zapisz_zaklecie", [
            zaklecie.nazwa,
            zaklecie.inkantacja,
            zaklecie.poziom_trudnosci,
            zaklecie.nazwa_bazowego,
            zaklecie.kategoria,
            zaklecie.kod_przedmiotu,
            nauczyciel["id"],
            id_zaklecia,
        ])
    connection.commit()
    return {"id_zaklecia": id_zaklecia.getvalue()}
