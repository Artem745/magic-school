-- lista do przelacznika uzytkownika
CREATE OR REPLACE VIEW v_uzytkownicy AS
SELECT 'uczen' AS rola, id_ucznia AS id, imie || ' ' || nazwisko AS nazwa
FROM uczen
UNION ALL
SELECT 'nauczyciel', id_nauczyciela, imie || ' ' || nazwisko
FROM nauczyciel;

-- uczniowie z nazwa domu
CREATE OR REPLACE VIEW v_uczniowie AS
SELECT u.id_ucznia AS id, u.imie, u.nazwisko, u.rok_nauki,
       d.nazwa AS dom, u.srednia_ogolna
FROM uczen u
JOIN dom d ON d.id_domu = u.id_domu;

-- oceny (bez anulowanych), id_nauczyciela do filtrowania "tylko moje przedmioty"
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
SELECT p.id_przedmiotu AS id, p.kod, p.nazwa, p.rok_nauki, p.opis,
       TRIM(n.tytul || ' ' || n.imie || ' ' || n.nazwisko) AS nauczyciel
FROM przedmiot p
JOIN nauczyciel n ON n.id_nauczyciela = p.id_nauczyciela;

-- nauczyciele: ich przedmioty i dom, ktorego sa opiekunami
CREATE OR REPLACE VIEW v_nauczyciele AS
SELECT n.id_nauczyciela AS id, n.imie, n.nazwisko, n.tytul,
       d.nazwa AS opiekun_domu,
       (SELECT LISTAGG(p.nazwa, ', ') WITHIN GROUP (ORDER BY p.rok_nauki, p.nazwa)
          FROM przedmiot p
         WHERE p.id_nauczyciela = n.id_nauczyciela) AS przedmioty
FROM nauczyciel n
LEFT JOIN dom d ON d.id_opiekuna = n.id_nauczyciela;

PROMPT
PROMPT Sprawdzenie widokow
SELECT * FROM v_uzytkownicy FETCH FIRST 5 ROWS ONLY;
SELECT * FROM v_uczniowie   FETCH FIRST 5 ROWS ONLY;
SELECT * FROM v_oceny       FETCH FIRST 5 ROWS ONLY;
SELECT * FROM v_srednie     FETCH FIRST 5 ROWS ONLY;
SELECT * FROM v_przedmioty  FETCH FIRST 5 ROWS ONLY;
SELECT * FROM v_nauczyciele FETCH FIRST 5 ROWS ONLY;
