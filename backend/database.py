import os

import oracledb
from dotenv import load_dotenv

load_dotenv()

pool = None


def open_pool():
    """Pula polaczen - tworzona raz, przy starcie aplikacji."""
    global pool
    pool = oracledb.create_pool(
        user=os.getenv("ORACLE_USER"),
        password=os.getenv("ORACLE_PASSWORD"),
        dsn=os.getenv("ORACLE_DSN"),
        min=1,
        max=5,
    )


def close_pool():
    pool.close()


def get_connection():
    """Daje jedno polaczenie na jedno zapytanie HTTP.

    Po zakonczeniu polaczenie wraca do puli, a niezatwierdzone zmiany
    sa wycofywane. Dlatego po kazdej zmianie danych trzeba dac commit().
    """
    with pool.acquire() as connection:
        yield connection


def fetch_all(cursor):
    """Zamienia wiersze z kursora na liste slownikow (czyli na JSON)."""
    columns = [column[0].lower() for column in cursor.description]
    return [dict(zip(columns, row)) for row in cursor.fetchall()]


def query(connection, sql, **params):
    with connection.cursor() as cursor:
        cursor.execute(sql, params)
        return fetch_all(cursor)


def enable_output(cursor):
    """Wlacza DBMS_OUTPUT i czysci to, co zostalo z poprzednich wywolan."""
    cursor.callproc("dbms_output.disable")
    cursor.callproc("dbms_output.enable", [None])  # None = bufor bez limitu


def read_output(cursor):
    """Czyta linie wypisane przez DBMS_OUTPUT.PUT_LINE."""
    line = cursor.var(str)
    status = cursor.var(int)
    lines = []
    while True:
        cursor.callproc("dbms_output.get_line", [line, status])
        if status.getvalue() != 0:  # 0 = jest linia, 1 = koniec
            return lines
        lines.append(line.getvalue() or "")
