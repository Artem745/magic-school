-- =====================================================================
-- Szkoła Magii – Dzienniczek Ucznia i Oceny
-- 02_dane_testowe.sql: dane demonstracyjne
-- Uruchomienie w sqlplus (po 01_tables.sql):  @/db/02_dane_testowe.sql
--
-- Klucze obce są wyszukiwane podzapytaniami po nazwie/e-mailu/kodzie,
-- więc skrypt nie zależy od konkretnych wartości ID.
-- Teksty w danych są bez polskich znaków, żeby sqlplus w kontenerze
-- nie zamienił ich na "?".
-- =====================================================================

SET FEEDBACK OFF
SET DEFINE OFF

-- ---------------------------------------------------------------------
-- Nauczyciele
-- ---------------------------------------------------------------------
INSERT INTO nauczyciel (imie, nazwisko, email, tytul, data_zatrudnienia)
VALUES ('Albertyna', 'Kruk', 'a.kruk@szkola-magii.test', 'prof.', DATE '1998-09-01');
INSERT INTO nauczyciel (imie, nazwisko, email, tytul, data_zatrudnienia)
VALUES ('Bogumil', 'Smoczynski', 'b.smoczynski@szkola-magii.test', 'prof.', DATE '2005-09-01');
INSERT INTO nauczyciel (imie, nazwisko, email, tytul, data_zatrudnienia)
VALUES ('Celina', 'Wilk', 'c.wilk@szkola-magii.test', 'dr', DATE '2010-09-01');
INSERT INTO nauczyciel (imie, nazwisko, email, tytul, data_zatrudnienia)
VALUES ('Dobromir', 'Jelen', 'd.jelen@szkola-magii.test', 'mgr', DATE '2015-09-01');
INSERT INTO nauczyciel (imie, nazwisko, email, tytul, data_zatrudnienia)
VALUES ('Eliza', 'Sowa', 'e.sowa@szkola-magii.test', 'dr', DATE '2019-09-01');

-- ---------------------------------------------------------------------
-- Domy (każdy z opiekunem-nauczycielem)
-- ---------------------------------------------------------------------
INSERT INTO dom (nazwa, herb, id_opiekuna, rok_zalozenia)
VALUES ('Smocze Gniazdo', 'czerwony smok',
        (SELECT id_nauczyciela FROM nauczyciel WHERE email = 'b.smoczynski@szkola-magii.test'), 1650);
INSERT INTO dom (nazwa, herb, id_opiekuna, rok_zalozenia)
VALUES ('Sowia Wieza', 'srebrna sowa',
        (SELECT id_nauczyciela FROM nauczyciel WHERE email = 'e.sowa@szkola-magii.test'), 1650);
INSERT INTO dom (nazwa, herb, id_opiekuna, rok_zalozenia)
VALUES ('Wilcza Nora', 'szary wilk',
        (SELECT id_nauczyciela FROM nauczyciel WHERE email = 'c.wilk@szkola-magii.test'), 1651);
INSERT INTO dom (nazwa, herb, id_opiekuna, rok_zalozenia)
VALUES ('Jelenia Dolina', 'zloty jelen',
        (SELECT id_nauczyciela FROM nauczyciel WHERE email = 'd.jelen@szkola-magii.test'), 1652);

-- ---------------------------------------------------------------------
-- Uczniowie (po 3 w każdym domu, lata nauki 1-4)
-- ---------------------------------------------------------------------
INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Jan', 'Kowalski', DATE '2014-03-12', 1, (SELECT id_domu FROM dom WHERE nazwa = 'Smocze Gniazdo'), 'jan.kowalski@szkola-magii.test');
INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Anna', 'Nowak', DATE '2013-07-21', 2, (SELECT id_domu FROM dom WHERE nazwa = 'Smocze Gniazdo'), 'anna.nowak@szkola-magii.test');
INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Piotr', 'Zielinski', DATE '2011-01-05', 4, (SELECT id_domu FROM dom WHERE nazwa = 'Smocze Gniazdo'), 'piotr.zielinski@szkola-magii.test');

INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Maria', 'Wisniewska', DATE '2014-05-30', 1, (SELECT id_domu FROM dom WHERE nazwa = 'Sowia Wieza'), 'maria.wisniewska@szkola-magii.test');
INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Tomasz', 'Lewandowski', DATE '2012-11-11', 3, (SELECT id_domu FROM dom WHERE nazwa = 'Sowia Wieza'), 'tomasz.lewandowski@szkola-magii.test');
INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Zofia', 'Wojcik', DATE '2013-02-14', 2, (SELECT id_domu FROM dom WHERE nazwa = 'Sowia Wieza'), 'zofia.wojcik@szkola-magii.test');

INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Michal', 'Kaminski', DATE '2014-09-09', 1, (SELECT id_domu FROM dom WHERE nazwa = 'Wilcza Nora'), 'michal.kaminski@szkola-magii.test');
INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Julia', 'Kowalczyk', DATE '2011-06-18', 4, (SELECT id_domu FROM dom WHERE nazwa = 'Wilcza Nora'), 'julia.kowalczyk@szkola-magii.test');
INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Kacper', 'Zajac', DATE '2012-04-02', 3, (SELECT id_domu FROM dom WHERE nazwa = 'Wilcza Nora'), 'kacper.zajac@szkola-magii.test');

INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Natalia', 'Krol', DATE '2013-10-27', 2, (SELECT id_domu FROM dom WHERE nazwa = 'Jelenia Dolina'), 'natalia.krol@szkola-magii.test');
INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Adam', 'Mazur', DATE '2014-12-03', 1, (SELECT id_domu FROM dom WHERE nazwa = 'Jelenia Dolina'), 'adam.mazur@szkola-magii.test');
INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Ola', 'Pawlak', DATE '2012-08-08', 3, (SELECT id_domu FROM dom WHERE nazwa = 'Jelenia Dolina'), 'ola.pawlak@szkola-magii.test');

-- ---------------------------------------------------------------------
-- Semestry: poprzedni zamknięty, bieżący otwarty
-- ---------------------------------------------------------------------
INSERT INTO semestr (nazwa, data_od, data_do, status)
VALUES ('Lato 2026', DATE '2026-02-15', DATE '2026-06-30', 'ZAMKNIETY');
INSERT INTO semestr (nazwa, data_od, data_do, status)
VALUES ('Zima 2026/27', DATE '2026-10-01', DATE '2027-02-14', 'OTWARTY');

-- ---------------------------------------------------------------------
-- Przedmioty
-- ---------------------------------------------------------------------
INSERT INTO przedmiot (kod, nazwa, id_nauczyciela, rok_nauki_min)
VALUES ('ZAK101', 'Zaklecia', (SELECT id_nauczyciela FROM nauczyciel WHERE email = 'a.kruk@szkola-magii.test'), 1);
INSERT INTO przedmiot (kod, nazwa, id_nauczyciela, rok_nauki_min)
VALUES ('ELI101', 'Eliksiry', (SELECT id_nauczyciela FROM nauczyciel WHERE email = 'b.smoczynski@szkola-magii.test'), 1);
INSERT INTO przedmiot (kod, nazwa, id_nauczyciela, rok_nauki_min)
VALUES ('ZIE101', 'Zielarstwo', (SELECT id_nauczyciela FROM nauczyciel WHERE email = 'd.jelen@szkola-magii.test'), 1);
INSERT INTO przedmiot (kod, nazwa, id_nauczyciela, rok_nauki_min)
VALUES ('OPC201', 'Obrona przed czarna magia', (SELECT id_nauczyciela FROM nauczyciel WHERE email = 'c.wilk@szkola-magii.test'), 2);
INSERT INTO przedmiot (kod, nazwa, id_nauczyciela, rok_nauki_min)
VALUES ('TRA301', 'Transmutacja', (SELECT id_nauczyciela FROM nauczyciel WHERE email = 'e.sowa@szkola-magii.test'), 3);

-- ---------------------------------------------------------------------
-- Ewidencja (kategorie zaklęć)
-- ---------------------------------------------------------------------
INSERT INTO ewidencja (kategoria, poziom_dostepu, opis)
VALUES ('Uroki', 'PODSTAWOWY', 'Proste zaklecia codziennego uzytku');
INSERT INTO ewidencja (kategoria, poziom_dostepu, opis)
VALUES ('Transmutacje', 'ZAAWANSOWANY', 'Zmiana ksztaltu i materii');
INSERT INTO ewidencja (kategoria, poziom_dostepu, opis)
VALUES ('Klatwy', 'ZAKAZANY', 'Tylko do nauki obrony, pod nadzorem nauczyciela');

-- ---------------------------------------------------------------------
-- Zaklęcia: najpierw bazowe, potem pochodne (self-join)
-- ---------------------------------------------------------------------
INSERT INTO zaklecie (nazwa, inkantacja, poziom_trudnosci, id_ewidencji, id_przedmiotu)
VALUES ('Swiatlo', 'Lucerna', 1,
        (SELECT id_ewidencji FROM ewidencja WHERE kategoria = 'Uroki'),
        (SELECT id_przedmiotu FROM przedmiot WHERE kod = 'ZAK101'));
INSERT INTO zaklecie (nazwa, inkantacja, poziom_trudnosci, id_ewidencji, id_przedmiotu)
VALUES ('Lewitacja', 'Levitas', 2,
        (SELECT id_ewidencji FROM ewidencja WHERE kategoria = 'Uroki'),
        (SELECT id_przedmiotu FROM przedmiot WHERE kod = 'ZAK101'));
INSERT INTO zaklecie (nazwa, inkantacja, poziom_trudnosci, id_ewidencji, id_przedmiotu)
VALUES ('Tarcza', 'Scutum', 4,
        (SELECT id_ewidencji FROM ewidencja WHERE kategoria = 'Uroki'),
        (SELECT id_przedmiotu FROM przedmiot WHERE kod = 'OPC201'));
INSERT INTO zaklecie (nazwa, inkantacja, poziom_trudnosci, id_ewidencji, id_przedmiotu)
VALUES ('Przemiana kubka w zabe', 'Mutatio', 5,
        (SELECT id_ewidencji FROM ewidencja WHERE kategoria = 'Transmutacje'),
        (SELECT id_przedmiotu FROM przedmiot WHERE kod = 'TRA301'));
INSERT INTO zaklecie (nazwa, inkantacja, poziom_trudnosci, id_ewidencji, id_przedmiotu)
VALUES ('Klatwa splatania', 'Nexus', 6,
        (SELECT id_ewidencji FROM ewidencja WHERE kategoria = 'Klatwy'),
        (SELECT id_przedmiotu FROM przedmiot WHERE kod = 'OPC201'));

-- pochodne
INSERT INTO zaklecie (nazwa, inkantacja, poziom_trudnosci, id_zaklecia_bazowego, id_ewidencji, id_przedmiotu)
VALUES ('Wielkie swiatlo', 'Lucerna Magna', 3,
        (SELECT id_zaklecia FROM zaklecie WHERE nazwa = 'Swiatlo'),
        (SELECT id_ewidencji FROM ewidencja WHERE kategoria = 'Uroki'),
        (SELECT id_przedmiotu FROM przedmiot WHERE kod = 'ZAK101'));
INSERT INTO zaklecie (nazwa, inkantacja, poziom_trudnosci, id_zaklecia_bazowego, id_ewidencji, id_przedmiotu)
VALUES ('Wzmocniona tarcza', 'Scutum Maximum', 7,
        (SELECT id_zaklecia FROM zaklecie WHERE nazwa = 'Tarcza'),
        (SELECT id_ewidencji FROM ewidencja WHERE kategoria = 'Uroki'),
        (SELECT id_przedmiotu FROM przedmiot WHERE kod = 'OPC201'));

-- ---------------------------------------------------------------------
-- Zapisy na przedmioty
--   bieżący semestr: każdy uczeń na przedmioty dostępne dla jego roku
--   poprzedni semestr: uczniowie od 2. roku, według roku nauki sprzed roku
-- ---------------------------------------------------------------------
INSERT INTO zapis (id_ucznia, id_przedmiotu, id_semestru, data_zapisu)
SELECT u.id_ucznia, p.id_przedmiotu, s.id_semestru, s.data_od
FROM uczen u
JOIN przedmiot p ON p.rok_nauki_min <= u.rok_nauki
JOIN semestr s   ON s.nazwa = 'Zima 2026/27';

INSERT INTO zapis (id_ucznia, id_przedmiotu, id_semestru, data_zapisu)
SELECT u.id_ucznia, p.id_przedmiotu, s.id_semestru, s.data_od
FROM uczen u
JOIN przedmiot p ON p.rok_nauki_min <= u.rok_nauki - 1
JOIN semestr s   ON s.nazwa = 'Lato 2026'
WHERE u.rok_nauki >= 2;

-- ---------------------------------------------------------------------
-- Oceny: po 3 na każdy zapis (kartkówka waga 1, praca domowa waga 2,
-- sprawdzian waga 3), wartości 1-6 wyliczane deterministycznie
-- ---------------------------------------------------------------------
INSERT INTO ocena (id_zapisu, wartosc, waga, opis, data_wystawienia)
SELECT z.id_zapisu,
       MOD(z.id_ucznia * 7 + z.id_przedmiotu * 3 + n.nr * 5, 6) + 1,
       n.nr,
       CASE n.nr WHEN 1 THEN 'Kartkowka' WHEN 2 THEN 'Praca domowa' ELSE 'Sprawdzian' END,
       s.data_od + n.nr * 20
FROM zapis z
JOIN semestr s ON s.id_semestru = z.id_semestru
CROSS JOIN (SELECT LEVEL AS nr FROM dual CONNECT BY LEVEL <= 3) n;

-- Oceny praktyczne za zaklęcie (Lewitacja) z Zaklec w bieżącym semestrze
INSERT INTO ocena (id_zapisu, id_zaklecia, wartosc, waga, opis, data_wystawienia)
SELECT z.id_zapisu,
       (SELECT id_zaklecia FROM zaklecie WHERE nazwa = 'Lewitacja'),
       MOD(z.id_ucznia, 5) + 2,
       2,
       'Pokaz zaklecia: Lewitacja',
       DATE '2026-11-20'
FROM zapis z
JOIN przedmiot p ON p.id_przedmiotu = z.id_przedmiotu
JOIN semestr s   ON s.id_semestru = z.id_semestru
WHERE p.kod = 'ZAK101'
  AND s.nazwa = 'Zima 2026/27';

-- Jedna ocena anulowana (nie liczy się do średniej)
UPDATE ocena SET anulowana = 'T'
WHERE id_oceny = (SELECT MIN(id_oceny) FROM ocena);

-- ---------------------------------------------------------------------
-- Średnie: ważona w zapisie, ogólna ucznia z bieżącego semestru
-- (później będzie to liczył trigger + procedura)
-- ---------------------------------------------------------------------
UPDATE zapis z
SET srednia = (SELECT ROUND(SUM(o.wartosc * o.waga) / SUM(o.waga), 2)
               FROM ocena o
               WHERE o.id_zapisu = z.id_zapisu
                 AND o.anulowana = 'N');

UPDATE uczen u
SET srednia_ogolna = (SELECT ROUND(AVG(z.srednia), 2)
                      FROM zapis z
                      JOIN semestr s ON s.id_semestru = z.id_semestru
                      WHERE z.id_ucznia = u.id_ucznia
                        AND s.status = 'OTWARTY');

-- ---------------------------------------------------------------------
-- Przykładowe wiersze do przyszłego importu (jeden błędny: ocena 7)
-- ---------------------------------------------------------------------
INSERT INTO ocena_import (id_zapisu, wartosc, data_wystawienia)
SELECT MIN(id_zapisu), 5, DATE '2026-12-01' FROM zapis;
INSERT INTO ocena_import (id_zapisu, wartosc, data_wystawienia)
SELECT MAX(id_zapisu), 4.5, DATE '2026-12-01' FROM zapis;
INSERT INTO ocena_import (id_zapisu, wartosc, data_wystawienia)
SELECT MAX(id_zapisu), 7, DATE '2026-12-01' FROM zapis;

COMMIT;

SET FEEDBACK ON

PROMPT
PROMPT === Liczba wierszy w tabelach ===
SELECT 'NAUCZYCIEL' AS tabela, COUNT(*) AS wierszy FROM nauczyciel
UNION ALL SELECT 'DOM',          COUNT(*) FROM dom
UNION ALL SELECT 'UCZEN',        COUNT(*) FROM uczen
UNION ALL SELECT 'SEMESTR',      COUNT(*) FROM semestr
UNION ALL SELECT 'PRZEDMIOT',    COUNT(*) FROM przedmiot
UNION ALL SELECT 'ZAPIS',        COUNT(*) FROM zapis
UNION ALL SELECT 'EWIDENCJA',    COUNT(*) FROM ewidencja
UNION ALL SELECT 'ZAKLECIE',     COUNT(*) FROM zaklecie
UNION ALL SELECT 'OCENA',        COUNT(*) FROM ocena
UNION ALL SELECT 'AUDYT_OCEN',   COUNT(*) FROM audyt_ocen
UNION ALL SELECT 'OCENA_IMPORT', COUNT(*) FROM ocena_import;
