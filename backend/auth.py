from fastapi import Header, HTTPException


def get_current_user(x_rola: str = Header(None), x_id: int = Header(None)):
    if x_rola not in ("uczen", "nauczyciel") or x_id is None:
        raise HTTPException(401, "Wybierz uzytkownika")
    return {"rola": x_rola, "id": x_id}