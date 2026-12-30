"""Dane, ktore przychodza z frontendu.

Sprawdzamy tylko typy. Reguly (zakres oceny, uprawnienia nauczyciela itd.)
sprawdza baza danych.
"""
from datetime import date

from pydantic import BaseModel


class NowyUczen(BaseModel):
    imie: str
    nazwisko: str
    data_urodzenia: date | None = None
    rok_nauki: int
    nazwa_domu: str
    email: str | None = None
    haslo: str | None = None


class NowaOcena(BaseModel):
    id_zapisu: int
    wartosc: float
    waga: int = 1
    opis: str | None = None
    id_zaklecia: int | None = None


class KorektaOceny(BaseModel):
    nowa_wartosc: float
    powod: str


class AnulowanieOceny(BaseModel):
    powod: str


class WierszImportu(BaseModel):
    id_zapisu: int | None = None
    wartosc: float | None = None
    data_wystawienia: date | None = None


class NoweZaklecie(BaseModel):
    nazwa: str
    inkantacja: str | None = None
    poziom_trudnosci: int | None = None
    nazwa_bazowego: str | None = None
    kategoria: str
    kod_przedmiotu: str


class Logowanie(BaseModel):
    email: str
    haslo: str


class ZmianaHasla(BaseModel):
    stare_haslo: str
    nowe_haslo: str


class ResetHasla(BaseModel):
    rola: str
    id: int
    nowe_haslo: str
