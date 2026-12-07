-- =====================================================================
-- Szkoła Magii – Dzienniczek Ucznia i Oceny
-- 03_sprawdzenie.sql: pokaz w sqlplus, że tabele istnieją i dane się czytają
-- Uruchomienie w sqlplus:  @/db/03_sprawdzenie.sql
-- =====================================================================

SET LINESIZE 200
SET PAGESIZE 100
COLUMN tabela          FORMAT A14
COLUMN constraint_name FORMAT A26
COLUMN typ             FORMAT A12
COLUMN dom             FORMAT A16
COLUMN opiekun         FORMAT A22
COLUMN uczen           FORMAT A22
COLUMN przedmiot       FORMAT A28
COLUMN semestr         FORMAT A14
COLUMN zaklecie        FORMAT A22
COLUMN bazowe          FORMAT A12
COLUMN kategoria       FORMAT A14

PROMPT
PROMPT === 1. Tabele w schemacie ===
SELECT table_name AS tabela FROM user_tables ORDER BY table_name;

PROMPT
PROMPT === 2. Ograniczenia (P = klucz glowny, R = klucz obcy, U = unikalne, C = CHECK) ===
SELECT table_name AS tabela, constraint_name, constraint_type AS typ
FROM user_constraints
WHERE constraint_type IN ('P', 'R', 'U')
   OR (constraint_type = 'C' AND constraint_name LIKE 'CK%')
ORDER BY table_name, constraint_type, constraint_name;

PROMPT
PROMPT === 3. Domy i ich opiekunowie ===
SELECT d.nazwa AS dom,
       n.tytul || ' ' || n.imie || ' ' || n.nazwisko AS opiekun,
       (SELECT COUNT(*) FROM uczen u WHERE u.id_domu = d.id_domu) AS uczniow
FROM dom d
LEFT JOIN nauczyciel n ON n.id_nauczyciela = d.id_opiekuna
ORDER BY d.nazwa;

PROMPT
PROMPT === 4. Uczniowie ze srednia z biezacego semestru ===
SELECT u.imie || ' ' || u.nazwisko AS uczen, u.rok_nauki, d.nazwa AS dom, u.srednia_ogolna
FROM uczen u
JOIN dom d ON d.id_domu = u.id_domu
ORDER BY u.srednia_ogolna DESC NULLS LAST;

PROMPT
PROMPT === 5. Oceny jednego ucznia (Jan Kowalski) ===
SELECT p.nazwa AS przedmiot, s.nazwa AS semestr, o.wartosc, o.waga, o.opis, o.anulowana
FROM ocena o
JOIN zapis z     ON z.id_zapisu = o.id_zapisu
JOIN uczen u     ON u.id_ucznia = z.id_ucznia
JOIN przedmiot p ON p.id_przedmiotu = z.id_przedmiotu
JOIN semestr s   ON s.id_semestru = z.id_semestru
WHERE u.email = 'jan.kowalski@szkola-magii.test'
ORDER BY p.nazwa, o.data_wystawienia;

PROMPT
PROMPT === 6. Zaklecia z zakleciem bazowym (self-join) ===
SELECT z.nazwa AS zaklecie, b.nazwa AS bazowe, e.kategoria, z.poziom_trudnosci
FROM zaklecie z
LEFT JOIN zaklecie b ON b.id_zaklecia = z.id_zaklecia_bazowego
JOIN ewidencja e     ON e.id_ewidencji = z.id_ewidencji
ORDER BY z.poziom_trudnosci;

PROMPT
PROMPT === 7. Test CHECK: ocena 7 musi zostac odrzucona (oczekiwany blad ORA-02290) ===
INSERT INTO ocena (id_zapisu, wartosc) VALUES ((SELECT MIN(id_zapisu) FROM zapis), 7);
ROLLBACK;
