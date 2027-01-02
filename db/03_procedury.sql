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

  -- nowy uczen od razu jest zapisany na przedmioty swojego roku
  INSERT INTO zapis (id_ucznia, id_przedmiotu, id_semestru)
  SELECT p_id_ucznia, p.id_przedmiotu, s.id_semestru
  FROM przedmiot p
  CROSS JOIN semestr s
  WHERE p.rok_nauki = p_rok_nauki
    AND s.status = 'OTWARTY';
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20001, 'Nie ma domu o nazwie: ' || p_nazwa_domu);
  WHEN DUP_VAL_ON_INDEX THEN
    RAISE_APPLICATION_ERROR(-20002, 'Uczen z adresem ' || p_email || ' juz istnieje');
END dodaj_ucznia;
/

SHOW ERRORS PROCEDURE dodaj_ucznia

-- srednia ocen z jednego zapisu
CREATE OR REPLACE FUNCTION oblicz_srednia (
  p_id_zapisu IN zapis.id_zapisu%TYPE
) RETURN NUMBER AS
  v_srednia NUMBER;
BEGIN
  SELECT ROUND(SUM(wartosc * waga) / SUM(waga), 2)
  INTO v_srednia
  FROM ocena
  WHERE id_zapisu = p_id_zapisu
    AND anulowana = 'N';
  RETURN v_srednia;
END oblicz_srednia;
/

SHOW ERRORS FUNCTION oblicz_srednia

-- zapisuje srednia zapisu i srednia ogolna ucznia
CREATE OR REPLACE PROCEDURE przelicz_srednie (
  p_id_zapisu IN zapis.id_zapisu%TYPE
) AS
  v_id_ucznia zapis.id_ucznia%TYPE;
BEGIN
  UPDATE zapis
  SET srednia = oblicz_srednia(p_id_zapisu)
  WHERE id_zapisu = p_id_zapisu
  RETURNING id_ucznia INTO v_id_ucznia;

  UPDATE uczen u
  SET srednia_ogolna = (SELECT ROUND(AVG(z.srednia), 2)
                        FROM zapis z
                        JOIN semestr s ON s.id_semestru = z.id_semestru
                        WHERE z.id_ucznia = u.id_ucznia
                          AND s.status = 'OTWARTY')
  WHERE u.id_ucznia = v_id_ucznia;
END przelicz_srednie;
/

SHOW ERRORS PROCEDURE przelicz_srednie

CREATE OR REPLACE PROCEDURE wystaw_ocene (
  p_id_zapisu       IN  ocena.id_zapisu%TYPE,
  p_wartosc         IN  ocena.wartosc%TYPE,
  p_waga            IN  ocena.waga%TYPE,
  p_opis            IN  ocena.opis%TYPE,
  p_id_zaklecia     IN  ocena.id_zaklecia%TYPE,
  p_id_nauczyciela  IN  nauczyciel.id_nauczyciela%TYPE,
  p_id_oceny        OUT ocena.id_oceny%TYPE
) AS
  v_id_nauczyciela przedmiot.id_nauczyciela%TYPE;
  v_id_przedmiotu  przedmiot.id_przedmiotu%TYPE;
  v_ile            PLS_INTEGER;
BEGIN
  IF p_wartosc IS NULL OR p_wartosc NOT BETWEEN 1 AND 6
     OR p_waga IS NULL OR p_waga NOT BETWEEN 1 AND 5 THEN
    RAISE_APPLICATION_ERROR(-20005, 'Ocena musi byc od 1 do 6, a waga od 1 do 5');
  END IF;

  BEGIN
    SELECT p.id_nauczyciela, p.id_przedmiotu INTO v_id_nauczyciela, v_id_przedmiotu
    FROM zapis z
    JOIN przedmiot p ON p.id_przedmiotu = z.id_przedmiotu
    WHERE z.id_zapisu = p_id_zapisu;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20003, 'Nie ma takiego zapisu ucznia na przedmiot');
  END;

  IF p_id_nauczyciela IS NULL OR v_id_nauczyciela <> p_id_nauczyciela THEN
    RAISE_APPLICATION_ERROR(-20004, 'Nauczyciel nie prowadzi tego przedmiotu');
  END IF;

  IF p_id_zaklecia IS NOT NULL THEN
    SELECT COUNT(*) INTO v_ile
    FROM zaklecie
    WHERE id_zaklecia = p_id_zaklecia
      AND id_przedmiotu = v_id_przedmiotu;

    IF v_ile = 0 THEN
      RAISE_APPLICATION_ERROR(-20014, 'Zaklecie nie nalezy do tego przedmiotu');
    END IF;
  END IF;

  INSERT INTO ocena (id_zapisu, id_zaklecia, wartosc, waga, opis)
  VALUES (p_id_zapisu, p_id_zaklecia, p_wartosc, p_waga, p_opis)
  RETURNING id_oceny INTO p_id_oceny;
END wystaw_ocene;
/

SHOW ERRORS PROCEDURE wystaw_ocene

CREATE OR REPLACE PROCEDURE zapisz_zaklecie (
  p_nazwa           IN  zaklecie.nazwa%TYPE,
  p_inkantacja      IN  zaklecie.inkantacja%TYPE,
  p_poziom          IN  zaklecie.poziom_trudnosci%TYPE,
  p_nazwa_bazowego  IN  zaklecie.nazwa%TYPE,
  p_kategoria       IN  ewidencja.kategoria%TYPE,
  p_kod_przedmiotu  IN  przedmiot.kod%TYPE,
  p_id_nauczyciela  IN  nauczyciel.id_nauczyciela%TYPE,
  p_id_zaklecia     OUT zaklecie.id_zaklecia%TYPE
) AS
  v_id_ewidencji   ewidencja.id_ewidencji%TYPE;
  v_id_przedmiotu  przedmiot.id_przedmiotu%TYPE;
  v_id_nauczyciela przedmiot.id_nauczyciela%TYPE;
  v_id_bazowego    zaklecie.id_zaklecia%TYPE := NULL;
BEGIN
  BEGIN
    SELECT id_ewidencji INTO v_id_ewidencji
    FROM ewidencja WHERE kategoria = p_kategoria;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20006, 'Nie ma kategorii: ' || p_kategoria);
  END;

  BEGIN
    SELECT id_przedmiotu, id_nauczyciela INTO v_id_przedmiotu, v_id_nauczyciela
    FROM przedmiot WHERE kod = p_kod_przedmiotu;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20007, 'Nie ma przedmiotu o kodzie: ' || p_kod_przedmiotu);
  END;

  IF p_id_nauczyciela IS NULL OR v_id_nauczyciela <> p_id_nauczyciela THEN
    RAISE_APPLICATION_ERROR(-20004, 'Nauczyciel nie prowadzi tego przedmiotu');
  END IF;

  IF p_nazwa_bazowego IS NOT NULL THEN
    BEGIN
      SELECT id_zaklecia INTO v_id_bazowego
      FROM zaklecie WHERE nazwa = p_nazwa_bazowego;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20008, 'Nie ma zaklecia bazowego: ' || p_nazwa_bazowego);
    END;
  END IF;

  INSERT INTO zaklecie (nazwa, inkantacja, poziom_trudnosci, id_zaklecia_bazowego, id_ewidencji, id_przedmiotu)
  VALUES (p_nazwa, p_inkantacja, p_poziom, v_id_bazowego, v_id_ewidencji, v_id_przedmiotu)
  RETURNING id_zaklecia INTO p_id_zaklecia;
EXCEPTION
  WHEN DUP_VAL_ON_INDEX THEN
    RAISE_APPLICATION_ERROR(-20009, 'Zaklecie o nazwie ' || p_nazwa || ' juz istnieje');
END zapisz_zaklecie;
/

SHOW ERRORS PROCEDURE zapisz_zaklecie

-- ranking uczniow jednego domu wedlug sredniej, srednia calego domu
CREATE OR REPLACE PROCEDURE raport_domu (
  p_nazwa_domu  IN  dom.nazwa%TYPE,
  p_wynik       OUT SYS_REFCURSOR
) AS
  v_id_domu dom.id_domu%TYPE;
BEGIN
  BEGIN
    SELECT id_domu INTO v_id_domu FROM dom WHERE nazwa = p_nazwa_domu;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20001, 'Nie ma domu o nazwie: ' || p_nazwa_domu);
  END;

  OPEN p_wynik FOR
    SELECT RANK() OVER (ORDER BY u.srednia_ogolna DESC NULLS LAST) AS miejsce,
           u.imie, u.nazwisko, u.rok_nauki, u.srednia_ogolna,
           ROUND(AVG(u.srednia_ogolna) OVER (), 2) AS srednia_domu
    FROM uczen u
    WHERE u.id_domu = v_id_domu
    ORDER BY miejsce, u.nazwisko;
END raport_domu;
/

SHOW ERRORS PROCEDURE raport_domu

-- masowy import ocen z tabeli OCENA_IMPORT (BULK COLLECT + FORALL)
CREATE OR REPLACE PROCEDURE import_ocen (
  p_zaimportowano OUT NUMBER
) AS
  c_partia CONSTANT PLS_INTEGER := 100;

  CURSOR c_import IS
    SELECT id_importu, id_zapisu, wartosc, data_wystawienia
    FROM ocena_import
    WHERE blad IS NULL
    ORDER BY id_importu
    FOR UPDATE;

  TYPE t_wiersze IS TABLE OF c_import%ROWTYPE;
  TYPE t_bledy   IS TABLE OF ocena_import.blad%TYPE INDEX BY PLS_INTEGER;
  TYPE t_dobre   IS TABLE OF BOOLEAN INDEX BY PLS_INTEGER;

  v_wiersze  t_wiersze;
  v_bledy    t_bledy;  -- numer wiersza w partii -> tresc bledu
  v_dobre    t_dobre;  -- numery wierszy bez bledu
  v_nr       PLS_INTEGER;
  v_kod      PLS_INTEGER;
  v_bledow   PLS_INTEGER := 0;

  e_bledy_forall EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_bledy_forall, -24381);
BEGIN
  p_zaimportowano := 0;

  OPEN c_import;
  LOOP
    FETCH c_import BULK COLLECT INTO v_wiersze LIMIT c_partia;
    EXIT WHEN v_wiersze.COUNT = 0;

    v_bledy.DELETE;
    v_dobre.DELETE;

    BEGIN
      FORALL i IN 1 .. v_wiersze.COUNT SAVE EXCEPTIONS
        INSERT INTO ocena (id_zapisu, wartosc, opis, data_wystawienia)
        VALUES (v_wiersze(i).id_zapisu, v_wiersze(i).wartosc, 'Import ocen',
                NVL(v_wiersze(i).data_wystawienia, SYSDATE));
    EXCEPTION
      WHEN e_bledy_forall THEN
        FOR j IN 1 .. SQL%BULK_EXCEPTIONS.COUNT LOOP
          v_nr  := SQL%BULK_EXCEPTIONS(j).ERROR_INDEX;
          v_kod := SQL%BULK_EXCEPTIONS(j).ERROR_CODE;
          v_bledy(v_nr) := CASE v_kod
                             WHEN 20030 THEN 'ORA-20030: semestr jest zamkniety'
                             WHEN 2290  THEN 'ORA-02290: ocena musi byc od 1 do 6'
                             WHEN 2291  THEN 'ORA-02291: nie ma takiego zapisu'
                             WHEN 1400  THEN 'ORA-01400: brak zapisu lub oceny'
                             WHEN 20033 THEN 'ORA-20033: data spoza semestru'
                             ELSE SQLERRM(-v_kod)
                           END;
        END LOOP;
    END;

    -- srednie liczymy tez tutaj, bo przy bledach w FORALL trigger moze ich nie policzyc
    FOR i IN 1 .. v_wiersze.COUNT LOOP
      IF NOT v_bledy.EXISTS(i) THEN
        v_dobre(i) := TRUE;
        przelicz_srednie(v_wiersze(i).id_zapisu);
      END IF;
    END LOOP;

    -- dobre wiersze usuwamy, przy blednych zapisujemy powod
    FORALL i IN INDICES OF v_dobre
      DELETE FROM ocena_import WHERE id_importu = v_wiersze(i).id_importu;

    FORALL i IN INDICES OF v_bledy
      UPDATE ocena_import SET blad = v_bledy(i) WHERE id_importu = v_wiersze(i).id_importu;

    p_zaimportowano := p_zaimportowano + v_dobre.COUNT;
    v_bledow        := v_bledow + v_bledy.COUNT;
  END LOOP;
  CLOSE c_import;

  DBMS_OUTPUT.PUT_LINE('Zaimportowano: ' || p_zaimportowano || ', odrzucono: ' || v_bledow);
END import_ocen;
/

SHOW ERRORS PROCEDURE import_ocen
