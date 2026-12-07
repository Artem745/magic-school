-- =====================================================================
-- Szkoła Magii – Dzienniczek Ucznia i Oceny
-- 04_dodaj_ucznia.sql: pierwsza procedura CRUD i jej wywołanie
-- Uruchomienie w sqlplus:  @/db/04_dodaj_ucznia.sql
-- =====================================================================

CREATE OR REPLACE PROCEDURE dodaj_ucznia (
  p_imie            IN  uczen.imie%TYPE,
  p_nazwisko        IN  uczen.nazwisko%TYPE,
  p_data_urodzenia  IN  uczen.data_urodzenia%TYPE,
  p_rok_nauki       IN  uczen.rok_nauki%TYPE,
  p_nazwa_domu      IN  dom.nazwa%TYPE,
  p_email           IN  uczen.email%TYPE,
  p_id_ucznia       OUT uczen.id_ucznia%TYPE
) AS
  v_id_domu dom.id_domu%TYPE;
BEGIN
  SELECT id_domu INTO v_id_domu
  FROM dom
  WHERE nazwa = p_nazwa_domu;

  INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
  VALUES (p_imie, p_nazwisko, p_data_urodzenia, p_rok_nauki, v_id_domu, p_email)
  RETURNING id_ucznia INTO p_id_ucznia;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20001, 'Nie ma domu o nazwie: ' || p_nazwa_domu);
  WHEN DUP_VAL_ON_INDEX THEN
    RAISE_APPLICATION_ERROR(-20002, 'Uczen z adresem ' || p_email || ' juz istnieje');
END dodaj_ucznia;
/

SHOW ERRORS PROCEDURE dodaj_ucznia

-- ---------------------------------------------------------------------
-- Wywołanie
-- ---------------------------------------------------------------------
SET SERVEROUTPUT ON
VARIABLE v_id NUMBER

PROMPT
PROMPT === Dodanie ucznia ===
EXEC dodaj_ucznia('Kamil', 'Sikora', DATE '2014-04-04', 1, 'Wilcza Nora', 'kamil.sikora@szkola-magii.test', :v_id)
PRINT v_id

SELECT u.id_ucznia, u.imie, u.nazwisko, d.nazwa AS dom
FROM uczen u
JOIN dom d ON d.id_domu = u.id_domu
WHERE u.id_ucznia = :v_id;

PROMPT
PROMPT === Bledy: nieistniejacy dom (ORA-20001) i powtorzony e-mail (ORA-20002) ===
EXEC dodaj_ucznia('Test', 'Testowy', NULL, 1, 'Nie ma takiego', 'test@szkola-magii.test', :v_id)
EXEC dodaj_ucznia('Kamil', 'Sikora', NULL, 1, 'Wilcza Nora', 'kamil.sikora@szkola-magii.test', :v_id)

COMMIT;
