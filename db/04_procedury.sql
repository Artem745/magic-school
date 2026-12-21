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
BEGIN
  IF p_wartosc IS NULL OR p_wartosc NOT BETWEEN 1 AND 6
     OR p_waga IS NULL OR p_waga NOT BETWEEN 1 AND 5 THEN
    RAISE_APPLICATION_ERROR(-20005, 'Ocena musi byc od 1 do 6, a waga od 1 do 5');
  END IF;

  BEGIN
    SELECT p.id_nauczyciela INTO v_id_nauczyciela
    FROM zapis z
    JOIN przedmiot p ON p.id_przedmiotu = z.id_przedmiotu
    WHERE z.id_zapisu = p_id_zapisu;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20003, 'Nie ma takiego zapisu ucznia na przedmiot');
  END;

  IF v_id_nauczyciela <> p_id_nauczyciela THEN
    RAISE_APPLICATION_ERROR(-20004, 'Nauczyciel nie prowadzi tego przedmiotu');
  END IF;

  INSERT INTO ocena (id_zapisu, id_zaklecia, wartosc, waga, opis)
  VALUES (p_id_zapisu, p_id_zaklecia, p_wartosc, p_waga, p_opis)
  RETURNING id_oceny INTO p_id_oceny;

  przelicz_srednie(p_id_zapisu);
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

  IF v_id_nauczyciela <> p_id_nauczyciela THEN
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
