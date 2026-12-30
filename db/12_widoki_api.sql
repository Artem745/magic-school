-- widoki potrzebne dla backendu (uruchomic po 11_hasla_testowe.sql)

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
