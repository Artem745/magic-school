from contextlib import asynccontextmanager

import oracledb
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

import database
from errors import database_error_handler
from routers import logowanie, oceny, raporty, slowniki, uczniowie, zaklecia


@asynccontextmanager
async def lifespan(app: FastAPI):
    database.open_pool()    # przy starcie
    yield
    database.close_pool()   # przy zamknieciu


app = FastAPI(title="Szkola Magii - API", lifespan=lifespan)

# pozwala frontendowi React (inny port) laczyc sie z API
app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:5173", "http://localhost:3000", "http://localhost:5174"],
    allow_methods=["*"],
    allow_headers=["*"],
)

# kazdy blad z bazy zamieniamy na czytelna odpowiedz HTTP
app.add_exception_handler(oracledb.DatabaseError, database_error_handler)

app.include_router(logowanie.router)
app.include_router(slowniki.router)
app.include_router(uczniowie.router)
app.include_router(oceny.router)
app.include_router(zaklecia.router)
app.include_router(raporty.router)
