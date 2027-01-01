CREATE OR REPLACE PACKAGE pkg_logowanie AS
  FUNCTION czy_administrator (
    p_rola  IN VARCHAR2,
    p_id    IN NUMBER
  ) RETURN VARCHAR2;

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

  PROCEDURE resetuj_haslo (
    p_kto_rola  IN VARCHAR2,
    p_kto_id    IN NUMBER,
    p_rola      IN VARCHAR2,
    p_id        IN NUMBER,
    p_nowe      IN VARCHAR2
  );
END pkg_logowanie;
/

SHOW ERRORS PACKAGE pkg_logowanie

CREATE OR REPLACE PACKAGE BODY pkg_logowanie AS

  -- hasla nie zapisujemy wprost, tylko: sol$skrot (SHA512 liczony wiele razy)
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
      SELECT haslo INTO v_haslo FROM uczen WHERE id_ucznia = p_id;
    ELSIF p_rola = 'nauczyciel' THEN
      SELECT haslo INTO v_haslo FROM nauczyciel WHERE id_nauczyciela = p_id;
    ELSIF p_rola = 'administrator' THEN
      SELECT haslo INTO v_haslo FROM administrator WHERE id_administratora = p_id;
    ELSE
      RAISE NO_DATA_FOUND;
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
    ELSIF p_rola = 'nauczyciel' THEN
      UPDATE nauczyciel SET haslo = v_haslo WHERE id_nauczyciela = p_id;
    ELSIF p_rola = 'administrator' THEN
      UPDATE administrator SET haslo = v_haslo WHERE id_administratora = p_id;
    ELSE
      RAISE_APPLICATION_ERROR(-20052, 'Nie ma takiego uzytkownika');
    END IF;

    IF SQL%ROWCOUNT = 0 THEN
      RAISE_APPLICATION_ERROR(-20052, 'Nie ma takiego uzytkownika');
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
      SELECT 'administrator' AS rola, id_administratora AS id,
             imie || ' ' || nazwisko AS nazwa, haslo
      FROM administrator
      WHERE LOWER(email) = LOWER(TRIM(p_email))
      UNION ALL
      SELECT 'nauczyciel', id_nauczyciela, imie || ' ' || nazwisko, haslo
      FROM nauczyciel
      WHERE LOWER(email) = LOWER(TRIM(p_email))
      UNION ALL
      SELECT 'uczen', id_ucznia, imie || ' ' || nazwisko, haslo
      FROM uczen
      WHERE LOWER(email) = LOWER(TRIM(p_email));
  BEGIN
    FOR r IN c_konta LOOP
      IF czy_zgodne(p_haslo, r.haslo) THEN
        OPEN p_wynik FOR
          SELECT r.rola AS rola, r.id AS id, r.nazwa AS nazwa FROM dual;
        RETURN;
      END IF;
    END LOOP;

    RAISE_APPLICATION_ERROR(-20050, 'Nieprawidlowy e-mail lub haslo');
  END zaloguj;

  FUNCTION czy_administrator (
    p_rola  IN VARCHAR2,
    p_id    IN NUMBER
  ) RETURN VARCHAR2 IS
    v_ile PLS_INTEGER;
  BEGIN
    SELECT COUNT(*) INTO v_ile
    FROM administrator
    WHERE id_administratora = p_id AND p_rola = 'administrator';
    RETURN CASE v_ile WHEN 1 THEN 'T' ELSE 'N' END;
  END czy_administrator;

  PROCEDURE resetuj_haslo (
    p_kto_rola  IN VARCHAR2,
    p_kto_id    IN NUMBER,
    p_rola      IN VARCHAR2,
    p_id        IN NUMBER,
    p_nowe      IN VARCHAR2
  ) IS
  BEGIN
    IF czy_administrator(p_kto_rola, p_kto_id) = 'N' THEN
      RAISE_APPLICATION_ERROR(-20054, 'Tylko administrator moze zresetowac haslo');
    END IF;
    zapisz_haslo(p_rola, p_id, p_nowe);
  END resetuj_haslo;

END pkg_logowanie;
/

SHOW ERRORS PACKAGE BODY pkg_logowanie

-- hasla do kont testowych
BEGIN
  FOR u IN (SELECT id_ucznia FROM uczen WHERE haslo IS NULL) LOOP
    pkg_logowanie.ustaw_haslo('uczen', u.id_ucznia, 'Uczen2026!');
  END LOOP;

  FOR n IN (SELECT id_nauczyciela FROM nauczyciel WHERE haslo IS NULL) LOOP
    pkg_logowanie.ustaw_haslo('nauczyciel', n.id_nauczyciela, 'Nauczyciel2026!');
  END LOOP;

  FOR a IN (SELECT id_administratora FROM administrator WHERE haslo IS NULL) LOOP
    pkg_logowanie.ustaw_haslo('administrator', a.id_administratora, 'Admin2026!');
  END LOOP;

  COMMIT;
END;
/

PROMPT
PROMPT Konta z haslem
SELECT 'UCZEN' AS tabela, COUNT(haslo) AS z_haslem, COUNT(*) AS wszystkich FROM uczen
UNION ALL
SELECT 'NAUCZYCIEL', COUNT(haslo), COUNT(*) FROM nauczyciel
UNION ALL
SELECT 'ADMINISTRATOR', COUNT(haslo), COUNT(*) FROM administrator;
