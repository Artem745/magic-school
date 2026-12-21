import os

import oracledb
from dotenv import load_dotenv
from fastapi import HTTPException

load_dotenv()


def get_conn():
    conn = oracledb.connect(
        user=os.environ["ORACLE_USER"],
        password=os.environ["ORACLE_PASSWORD"],
        dsn=os.environ["ORACLE_DSN"],
    )
    try:
        yield conn
    finally:
        conn.close()


def query(conn, sql, params=None):
    cur = conn.cursor()
    cur.execute(sql, params or {})
    cols = [c[0].lower() for c in cur.description]
    rows = [dict(zip(cols, row)) for row in cur.fetchall()]
    cur.close()
    return rows


def komunikat(e):
    err = e.args[0]
    kod = getattr(err, "code", 0)
    tekst = getattr(err, "message", str(err)).split("\n")[0]
    if 20000 <= kod <= 20999:
        return tekst.split(": ", 1)[-1]
    return "Niepoprawne dane lub blad bazy: " + tekst


def call_proc(conn, name, args, out_type=None):
    """Wola procedure i robi COMMIT. Gdy podano out_type, na koncu dodaje parametr OUT i zwraca jego wartosc."""
    cur = conn.cursor()
    try:
        out = cur.var(out_type) if out_type else None
        cur.callproc(name, args + [out] if out else args)
        conn.commit()
        return out.getvalue() if out else None
    except oracledb.DatabaseError as e:
        conn.rollback()
        raise HTTPException(400, komunikat(e))
    finally:
        cur.close()


def call_cursor(conn, name, args):
    """Wola procedure, ktorej ostatni parametr OUT to SYS_REFCURSOR, i zwraca wiersze jako liste slownikow."""
    cur = conn.cursor()
    try:
        out = conn.cursor()
        cur.callproc(name, args + [out])
        cols = [c[0].lower() for c in out.description]
        return [dict(zip(cols, row)) for row in out.fetchall()]
    except oracledb.DatabaseError as e:
        raise HTTPException(400, komunikat(e))
    finally:
        cur.close()
