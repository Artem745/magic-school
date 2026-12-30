BEGIN
  FOR t IN (
    SELECT table_name FROM user_tables
    WHERE table_name IN ('UCZEN', 'NAUCZYCIEL')
    MINUS
    SELECT table_name FROM user_tab_columns
    WHERE column_name = 'HASLO'
  ) LOOP
    EXECUTE IMMEDIATE 'ALTER TABLE ' || t.table_name || ' ADD (haslo VARCHAR2(200))';
  END LOOP;
END;
/

CREATE OR REPLACE PACKAGE pkg_logowanie AS
  e_zle_dane EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_zle_dane, -20050);

  PROCEDURE ustaw_haslo (
    p_rola   IN VARCHAR2,
    p_id     IN NUMBER,
    p_haslo  IN VARCHAR2
  );

  PROCEDURE zmien_haslo (
    p_rola   IN VARCHAR2,
    p_id     IN NUMBER,
    p_stare  IN VARCHAR2,
    p_nowe   IN VARCHAR2
  );

  PROCEDURE zaloguj (
    p_email  IN  VARCHAR2,
    p_haslo  IN  VARCHAR2,
    p_wynik  OUT SYS_REFCURSOR
  );
END pkg_logowanie;
/

SHOW ERRORS PACKAGE pkg_logowanie

CREATE OR REPLACE PACKAGE BODY pkg_logowanie AS

  c_powtorzen   CONSTANT PLS_INTEGER := 5000;
  c_min_dlugosc CONSTANT PLS_INTEGER := 8;

  FUNCTION skrot (
    p_haslo  IN VARCHAR2,
    p_sol    IN VARCHAR2
  ) RETURN VARCHAR2 IS
    v_skrot VARCHAR2(128) := p_sol;
  BEGIN
    FOR i IN 1 .. c_powtorzen LOOP
      SELECT RAWTOHEX(STANDARD_HASH(v_skrot || p_haslo, 'SHA512'))
      INTO v_skrot
      FROM dual;
    END LOOP;
    RETURN v_skrot;
  END skrot;

  FUNCTION zaszyfruj (p_haslo IN VARCHAR2) RETURN VARCHAR2 IS
    v_sol VARCHAR2(32) := RAWTOHEX(SYS_GUID());
  BEGIN
    IF p_haslo IS NULL OR LENGTH(p_haslo) NOT BETWEEN c_min_dlugosc AND 100 THEN
      RAISE_APPLICATION_ERROR(-20051, 'Haslo musi miec od ' || c_min_dlugosc || ' do 100 znakow');
    END IF;
    RETURN v_sol || '$' || skrot(p_haslo, v_sol);
  END zaszyfruj;

  FUNCTION czy_zgodne (
    p_haslo     IN VARCHAR2,
    p_zapisane  IN VARCHAR2
  ) RETURN BOOLEAN IS
    v_sol VARCHAR2(32) := SUBSTR(p_zapisane, 1, 32);
  BEGIN
    IF p_haslo IS NULL OR LENGTH(p_haslo) > 100 OR p_zapisane IS NULL THEN
      RETURN FALSE;
    END IF;
    RETURN v_sol || '$' || skrot(p_haslo, v_sol) = p_zapisane;
  END czy_zgodne;

  FUNCTION pobierz_haslo (
    p_rola  IN VARCHAR2,
    p_id    IN NUMBER
  ) RETURN VARCHAR2 IS
    v_haslo uczen.haslo%TYPE;
  BEGIN
    IF p_rola = 'uczen' THEN
      SELECT haslo INTO v_haslo FROM uczen WHERE id_ucznia = p_id FOR UPDATE;
    ELSE
      SELECT haslo INTO v_haslo FROM nauczyciel
      WHERE id_nauczyciela = p_id AND p_rola = 'nauczyciel' FOR UPDATE;
    END IF;
    RETURN v_haslo;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20052, 'Nie ma takiego uzytkownika');
  END pobierz_haslo;

  PROCEDURE zapisz_haslo (
    p_rola   IN VARCHAR2,
    p_id     IN NUMBER,
    p_haslo  IN VARCHAR2
  ) IS
    v_haslo uczen.haslo%TYPE := zaszyfruj(p_haslo);
  BEGIN
    IF p_rola = 'uczen' THEN
      UPDATE uczen SET haslo = v_haslo WHERE id_ucznia = p_id;
    ELSE
      UPDATE nauczyciel SET haslo = v_haslo WHERE id_nauczyciela = p_id;
    END IF;
  END zapisz_haslo;

  PROCEDURE ustaw_haslo (
    p_rola   IN VARCHAR2,
    p_id     IN NUMBER,
    p_haslo  IN VARCHAR2
  ) IS
  BEGIN
    IF pobierz_haslo(p_rola, p_id) IS NOT NULL THEN
      RAISE_APPLICATION_ERROR(-20053, 'Uzytkownik ma juz haslo, mozna je tylko zmienic');
    END IF;
    zapisz_haslo(p_rola, p_id, p_haslo);
  END ustaw_haslo;

  PROCEDURE zmien_haslo (
    p_rola   IN VARCHAR2,
    p_id     IN NUMBER,
    p_stare  IN VARCHAR2,
    p_nowe   IN VARCHAR2
  ) IS
  BEGIN
    IF NOT czy_zgodne(p_stare, pobierz_haslo(p_rola, p_id)) THEN
      RAISE_APPLICATION_ERROR(-20050, 'Nieprawidlowe obecne haslo');
    END IF;
    zapisz_haslo(p_rola, p_id, p_nowe);
  END zmien_haslo;

  PROCEDURE zaloguj (
    p_email  IN  VARCHAR2,
    p_haslo  IN  VARCHAR2,
    p_wynik  OUT SYS_REFCURSOR
  ) IS
    CURSOR c_konta IS
      SELECT 'nauczyciel' AS rola, id_nauczyciela AS id,
             imie || ' ' || nazwisko AS nazwa, haslo
      FROM nauczyciel
      WHERE LOWER(email) = LOWER(TRIM(p_email))
      UNION ALL
      SELECT 'uczen', id_ucznia, imie || ' ' || nazwisko, haslo
      FROM uczen
      WHERE LOWER(email) = LOWER(TRIM(p_email));
    v_sprawdzone BOOLEAN := FALSE;
    v_pusty      VARCHAR2(128);
  BEGIN
    FOR r IN c_konta LOOP
      IF czy_zgodne(p_haslo, r.haslo) THEN
        OPEN p_wynik FOR
          SELECT r.rola AS rola, r.id AS id, r.nazwa AS nazwa FROM dual;
        RETURN;
      END IF;
      v_sprawdzone := v_sprawdzone OR r.haslo IS NOT NULL;
    END LOOP;

    IF NOT v_sprawdzone THEN
      v_pusty := skrot(SUBSTR(p_haslo, 1, 100), RAWTOHEX(SYS_GUID()));
    END IF;
    RAISE_APPLICATION_ERROR(-20050, 'Nieprawidlowy e-mail lub haslo');
  END zaloguj;

END pkg_logowanie;
/

SHOW ERRORS PACKAGE BODY pkg_logowanie
