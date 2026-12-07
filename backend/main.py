import oracledb
from fastapi import FastAPI

app = FastAPI()

def conn():
    return oracledb.connect(user="system", password="haslo", dsn="localhost:1521/FREEPDB1")

@app.get("/api/uczniowie")
def uczniowie():
    with conn() as c:
        cur = c.cursor()
        cur.execute("SELECT id_ucznia, imie, nazwisko FROM uczen")
        return [{"id": r[0], "imie": r[1], "nazwisko": r[2]} for r in cur]