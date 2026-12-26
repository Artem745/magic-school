
CREATE OR REPLACE PACKAGE pkg_szkola AS
  c_prog_zagrozenia CONSTANT NUMBER := 3;

  e_semestr_zamkniety EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_semestr_zamkniety, -20030);
  e_zakazana_zmiana EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_zakazana_zmiana, -20031);

  FUNCTION czy_zagrozony (p_id_ucznia IN uczen.id_ucznia%TYPE) RETURN VARCHAR2;

  PROCEDURE raport_srednich;

  PROCEDURE koryguj_ocene (
    p_id_oceny        IN ocena.id_oceny%TYPE,
    p_nowa_wartosc    IN ocena.wartosc%TYPE,
    p_powod           IN audyt_ocen.powod%TYPE,
    p_id_nauczyciela  IN nauczyciel.id_nauczyciela%TYPE
  );

  PROCEDURE anuluj_ocene (
    p_id_oceny        IN ocena.id_oceny%TYPE,
    p_powod           IN audyt_ocen.powod%TYPE,
    p_id_nauczyciela  IN nauczyciel.id_nauczyciela%TYPE
  );

  PROCEDURE zamknij_semestr (p_id_semestru IN semestr.id_semestru%TYPE);

  FUNCTION powod_zmiany RETURN VARCHAR2;
END pkg_szkola;
/

SHOW ERRORS PACKAGE pkg_szkola

CREATE OR REPLACE PACKAGE BODY pkg_szkola AS

  g_powod audyt_ocen.powod%TYPE;

  FUNCTION powod_zmiany RETURN VARCHAR2 IS
  BEGIN
    RETURN g_powod;
  END powod_zmiany;

  FUNCTION czy_zagrozony (p_id_ucznia IN uczen.id_ucznia%TYPE) RETURN VARCHAR2 IS
    v_srednia uczen.srednia_ogolna%TYPE;
  BEGIN
    SELECT srednia_ogolna INTO v_srednia
    FROM uczen
    WHERE id_ucznia = p_id_ucznia;

    IF v_srednia < c_prog_zagrozenia THEN
      RETURN 'T';
    END IF;
    RETURN 'N';
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20010, 'Nie ma ucznia o id ' || p_id_ucznia);
  END czy_zagrozony;

  PROCEDURE raport_srednich IS
    CURSOR c_domy IS
      SELECT d.id_domu, d.nazwa,
             COUNT(u.id_ucznia) AS liczba,
             ROUND(AVG(u.srednia_ogolna), 2) AS srednia
      FROM dom d
      LEFT JOIN uczen u ON u.id_domu = d.id_domu
      GROUP BY d.id_domu, d.nazwa
      ORDER BY srednia DESC NULLS LAST, d.nazwa;

    CURSOR c_uczniowie (p_id_domu dom.id_domu%TYPE) IS
      SELECT id_ucznia, imie || ' ' || nazwisko AS uczen, srednia_ogolna
      FROM uczen
      WHERE id_domu = p_id_domu
      ORDER BY srednia_ogolna DESC NULLS LAST, nazwisko;

    r_dom       c_domy%ROWTYPE;
    r_uczen     c_uczniowie%ROWTYPE;
    v_uwaga     VARCHAR2(20);
    v_zagrozeni PLS_INTEGER;
  BEGIN
    OPEN c_domy;
    LOOP
      FETCH c_domy INTO r_dom;
      EXIT WHEN c_domy%NOTFOUND;

      DBMS_OUTPUT.PUT_LINE(r_dom.nazwa || ': srednia domu '
                           || NVL(TO_CHAR(r_dom.srednia, 'FM0.00'), 'brak')
                           || ', uczniow ' || r_dom.liczba);
      v_zagrozeni := 0;

      OPEN c_uczniowie(r_dom.id_domu);
      LOOP
        FETCH c_uczniowie INTO r_uczen;
        EXIT WHEN c_uczniowie%NOTFOUND;

        v_uwaga := NULL;
        IF czy_zagrozony(r_uczen.id_ucznia) = 'T' THEN
          v_uwaga     := '  ZAGROZONY';
          v_zagrozeni := v_zagrozeni + 1;
        END IF;

        DBMS_OUTPUT.PUT_LINE('.   ' || RPAD(r_uczen.uczen, 25)
                             || NVL(TO_CHAR(r_uczen.srednia_ogolna, 'FM0.00'), 'brak') || v_uwaga);
      END LOOP;
      CLOSE c_uczniowie;

      DBMS_OUTPUT.PUT_LINE('.   zagrozonych: ' || v_zagrozeni);
    END LOOP;
    CLOSE c_domy;
  END raport_srednich;

  PROCEDURE zmien_ocene (
    p_id_oceny        IN ocena.id_oceny%TYPE,
    p_wartosc         IN ocena.wartosc%TYPE,
    p_anulowana       IN ocena.anulowana%TYPE,
    p_powod           IN audyt_ocen.powod%TYPE,
    p_id_nauczyciela  IN nauczyciel.id_nauczyciela%TYPE
  ) IS
    v_id_zapisu       ocena.id_zapisu%TYPE;
    v_id_nauczyciela  przedmiot.id_nauczyciela%TYPE;
  BEGIN
    IF TRIM(p_powod) IS NULL THEN
      RAISE_APPLICATION_ERROR(-20012, 'Zmiana oceny wymaga podania powodu');
    END IF;

    BEGIN
      SELECT o.id_zapisu, p.id_nauczyciela INTO v_id_zapisu, v_id_nauczyciela
      FROM ocena o
      JOIN zapis z     ON z.id_zapisu = o.id_zapisu
      JOIN przedmiot p ON p.id_przedmiotu = z.id_przedmiotu
      WHERE o.id_oceny = p_id_oceny;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20011, 'Nie ma oceny o id ' || p_id_oceny);
    END;

    IF p_id_nauczyciela IS NULL OR v_id_nauczyciela <> p_id_nauczyciela THEN
      RAISE_APPLICATION_ERROR(-20004, 'Nauczyciel nie prowadzi tego przedmiotu');
    END IF;

    g_powod := SUBSTRB(TRIM(p_powod), 1, 240);
    UPDATE ocena
    SET wartosc   = NVL(p_wartosc, wartosc),
        anulowana = NVL(p_anulowana, anulowana)
    WHERE id_oceny = p_id_oceny;
    g_powod := NULL;

    przelicz_srednie(v_id_zapisu);
  EXCEPTION
    WHEN OTHERS THEN
      g_powod := NULL;
      RAISE;
  END zmien_ocene;

  PROCEDURE koryguj_ocene (
    p_id_oceny        IN ocena.id_oceny%TYPE,
    p_nowa_wartosc    IN ocena.wartosc%TYPE,
    p_powod           IN audyt_ocen.powod%TYPE,
    p_id_nauczyciela  IN nauczyciel.id_nauczyciela%TYPE
  ) IS
  BEGIN
    IF p_nowa_wartosc IS NULL OR p_nowa_wartosc NOT BETWEEN 1 AND 6 THEN
      RAISE_APPLICATION_ERROR(-20005, 'Ocena musi byc od 1 do 6');
    END IF;
    zmien_ocene(p_id_oceny, p_nowa_wartosc, NULL, p_powod, p_id_nauczyciela);
  END koryguj_ocene;

  PROCEDURE anuluj_ocene (
    p_id_oceny        IN ocena.id_oceny%TYPE,
    p_powod           IN audyt_ocen.powod%TYPE,
    p_id_nauczyciela  IN nauczyciel.id_nauczyciela%TYPE
  ) IS
  BEGIN
    zmien_ocene(p_id_oceny, NULL, 'T', p_powod, p_id_nauczyciela);
  END anuluj_ocene;

  PROCEDURE zamknij_semestr (p_id_semestru IN semestr.id_semestru%TYPE) IS
    CURSOR c_zapisy IS
      SELECT z.id_zapisu, u.imie || ' ' || u.nazwisko AS uczen, p.nazwa AS przedmiot
      FROM zapis z
      JOIN uczen u     ON u.id_ucznia = z.id_ucznia
      JOIN przedmiot p ON p.id_przedmiotu = z.id_przedmiotu
      WHERE z.id_semestru = p_id_semestru
      ORDER BY u.nazwisko, u.imie, p.nazwa;

    v_nazwa      semestr.nazwa%TYPE;
    v_status     semestr.status%TYPE;
    v_srednia    zapis.srednia%TYPE;
    v_zapisow    PLS_INTEGER := 0;
    v_ponizej    PLS_INTEGER := 0;
  BEGIN
    BEGIN
      SELECT nazwa, status INTO v_nazwa, v_status
      FROM semestr
      WHERE id_semestru = p_id_semestru
      FOR UPDATE;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20013, 'Nie ma semestru o id ' || p_id_semestru);
    END;

    IF v_status = 'ZAMKNIETY' THEN
      RAISE_APPLICATION_ERROR(-20030, 'Semestr ' || v_nazwa || ' jest juz zamkniety');
    END IF;

    FOR r IN c_zapisy LOOP
      przelicz_srednie(r.id_zapisu);
      v_zapisow := v_zapisow + 1;

      SELECT srednia INTO v_srednia FROM zapis WHERE id_zapisu = r.id_zapisu;
      IF v_srednia < c_prog_zagrozenia THEN
        v_ponizej := v_ponizej + 1;
        DBMS_OUTPUT.PUT_LINE('.   ' || RPAD(r.uczen, 25) || RPAD(r.przedmiot, 36)
                             || TO_CHAR(v_srednia, 'FM0.00'));
      END IF;
    END LOOP;

    UPDATE semestr SET status = 'ZAMKNIETY' WHERE id_semestru = p_id_semestru;

    DBMS_OUTPUT.PUT_LINE('Semestr ' || v_nazwa || ' zamkniety. Zapisow: ' || v_zapisow
                         || ', ze srednia ponizej 3.0: ' || v_ponizej);
  END zamknij_semestr;

END pkg_szkola;
/

SHOW ERRORS PACKAGE BODY pkg_szkola
