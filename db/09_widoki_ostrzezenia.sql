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

PROMPT
PROMPT Uczniowie zagrozeni
SELECT * FROM v_zagrozeni ORDER BY srednia_ogolna, nazwisko;
