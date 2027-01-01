-- wszyscy uzytkownicy (lista do resetu hasla)
CREATE OR REPLACE VIEW v_uzytkownicy AS
SELECT 'uczen' AS rola, id_ucznia AS id, imie || ' ' || nazwisko AS nazwa
FROM uczen
UNION ALL
SELECT 'nauczyciel', id_nauczyciela, imie || ' ' || nazwisko
FROM nauczyciel
UNION ALL
SELECT 'administrator', id_administratora, imie || ' ' || nazwisko
FROM administrator;

-- uczniowie z nazwa domu
CREATE OR REPLACE VIEW v_uczniowie AS
SELECT u.id_ucznia AS id, u.imie, u.nazwisko, u.rok_nauki,
       d.nazwa AS dom, u.srednia_ogolna
FROM uczen u
JOIN dom d ON d.id_domu = u.id_domu;

-- oceny (bez anulowanych), id_nauczyciela do filtrowania
CREATE OR REPLACE VIEW v_oceny AS
SELECT o.id_oceny AS id, z.id_ucznia, p.id_nauczyciela,
       p.nazwa AS przedmiot, s.nazwa AS semestr,
       o.wartosc, o.waga, o.opis, o.data_wystawienia
FROM ocena o
JOIN zapis z     ON z.id_zapisu = o.id_zapisu
JOIN przedmiot p ON p.id_przedmiotu = z.id_przedmiotu
JOIN semestr s   ON s.id_semestru = z.id_semestru
WHERE o.anulowana = 'N';

-- srednie z przedmiotow
CREATE OR REPLACE VIEW v_srednie AS
SELECT z.id_ucznia, p.id_nauczyciela,
       p.nazwa AS przedmiot, s.nazwa AS semestr, z.srednia
FROM zapis z
JOIN przedmiot p ON p.id_przedmiotu = z.id_przedmiotu
JOIN semestr s   ON s.id_semestru = z.id_semestru;

-- przedmioty z nauczycielem
CREATE OR REPLACE VIEW v_przedmioty AS
SELECT p.id_przedmiotu AS id, p.kod, p.nazwa, p.rok_nauki, p.opis, p.id_nauczyciela,
       TRIM(n.tytul || ' ' || n.imie || ' ' || n.nazwisko) AS nauczyciel
FROM przedmiot p
JOIN nauczyciel n ON n.id_nauczyciela = p.id_nauczyciela;

-- nauczyciele(przedmioty i dom, ktorego sa opiekunami)
CREATE OR REPLACE VIEW v_nauczyciele AS
SELECT n.id_nauczyciela AS id, n.imie, n.nazwisko, n.tytul,
       d.nazwa AS opiekun_domu,
       (SELECT LISTAGG(p.nazwa, ', ') WITHIN GROUP (ORDER BY p.rok_nauki, p.nazwa)
          FROM przedmiot p
         WHERE p.id_nauczyciela = n.id_nauczyciela) AS przedmioty
FROM nauczyciel n
LEFT JOIN dom d ON d.id_opiekuna = n.id_nauczyciela;

-- zapisy ucznia na przedmioty (formularz wystawiania ocen)
CREATE OR REPLACE VIEW v_zapisy AS
SELECT z.id_zapisu AS id, z.id_ucznia, p.id_nauczyciela, p.id_przedmiotu,
       p.nazwa AS przedmiot, s.nazwa AS semestr, s.status AS status_semestru
FROM zapis z
JOIN przedmiot p ON p.id_przedmiotu = z.id_przedmiotu
JOIN semestr s   ON s.id_semestru = z.id_semestru;

-- zaklecia z zakleciem bazowym, kategoria i przedmiotem
CREATE OR REPLACE VIEW v_zaklecia AS
SELECT z.id_zaklecia AS id, z.nazwa, z.inkantacja, z.poziom_trudnosci,
       b.nazwa AS bazowe, e.kategoria,
       p.id_przedmiotu, p.nazwa AS przedmiot, p.id_nauczyciela
FROM zaklecie z
LEFT JOIN zaklecie b ON b.id_zaklecia = z.id_zaklecia_bazowego
JOIN ewidencja e     ON e.id_ewidencji = z.id_ewidencji
JOIN przedmiot p     ON p.id_przedmiotu = z.id_przedmiotu;

-- kategorie zaklec (lista do formularza)
CREATE OR REPLACE VIEW v_kategorie AS
SELECT id_ewidencji AS id, kategoria FROM ewidencja;

CREATE OR REPLACE VIEW v_zagrozeni AS
SELECT u.id_ucznia AS id, u.imie, u.nazwisko, u.rok_nauki,
       d.nazwa AS dom, u.srednia_ogolna
FROM uczen u
JOIN dom d ON d.id_domu = u.id_domu
WHERE pkg_szkola.czy_zagrozony(u.id_ucznia) = 'T';

CREATE OR REPLACE VIEW v_bledy_importu AS
SELECT id_importu AS id, id_zapisu, wartosc, data_wystawienia, blad
FROM ocena_import
WHERE blad IS NOT NULL;

-- domy z opiekunem (lista do formularzy i raportu)
CREATE OR REPLACE VIEW v_domy AS
SELECT d.id_domu AS id, d.nazwa, d.herb, d.rok_zalozenia,
       TRIM(n.tytul || ' ' || n.imie || ' ' || n.nazwisko) AS opiekun
FROM dom d
LEFT JOIN nauczyciel n ON n.id_nauczyciela = d.id_opiekuna;

-- semestry (potrzebne id do zamykania semestru)
CREATE OR REPLACE VIEW v_semestry AS
SELECT id_semestru AS id, nazwa, data_od, data_do, status
FROM semestr;

-- historia zmian ocen
CREATE OR REPLACE VIEW v_audyt AS
SELECT id_audytu AS id, id_oceny, operacja, stara_wartosc, nowa_wartosc,
       powod, uzytkownik, data_zmiany
FROM audyt_ocen;

PROMPT
PROMPT Sprawdzenie widokow
SELECT * FROM v_uzytkownicy FETCH FIRST 5 ROWS ONLY;
SELECT * FROM v_uczniowie   FETCH FIRST 5 ROWS ONLY;
SELECT * FROM v_oceny       FETCH FIRST 5 ROWS ONLY;
SELECT * FROM v_srednie     FETCH FIRST 5 ROWS ONLY;
SELECT * FROM v_przedmioty  FETCH FIRST 5 ROWS ONLY;
SELECT * FROM v_nauczyciele FETCH FIRST 5 ROWS ONLY;
SELECT * FROM v_zapisy      FETCH FIRST 5 ROWS ONLY;
SELECT * FROM v_zaklecia    FETCH FIRST 5 ROWS ONLY;
SELECT * FROM v_kategorie;
SELECT * FROM v_zagrozeni ORDER BY srednia_ogolna, nazwisko;
