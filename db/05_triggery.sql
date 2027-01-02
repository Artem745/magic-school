CREATE OR REPLACE TRIGGER trg_ocena_blokada
BEFORE INSERT OR UPDATE OR DELETE ON ocena
FOR EACH ROW
DECLARE
  v_nazwa  semestr.nazwa%TYPE;
  v_status semestr.status%TYPE;
  v_od  semestr.data_od%TYPE;
  v_do  semestr.data_do%TYPE;
BEGIN
  IF DELETING THEN
    RAISE_APPLICATION_ERROR(-20031, 'Ocen nie mozna usuwac, mozna je tylko anulowac');
  END IF;

  BEGIN
    SELECT s.nazwa, s.status, s.data_od, s.data_do
    INTO v_nazwa, v_status, v_od, v_do
    FROM zapis z
    JOIN semestr s ON s.id_semestru = z.id_semestru
    WHERE z.id_zapisu = :NEW.id_zapisu;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      NULL;
  END;

  IF v_status = 'ZAMKNIETY' THEN
    RAISE_APPLICATION_ERROR(-20030, 'Semestr ' || v_nazwa || ' jest zamkniety, ocen nie mozna zmieniac');
  END IF;
  
  IF INSERTING AND TRUNC(:NEW.data_wystawienia) NOT BETWEEN v_od AND v_do THEN
    RAISE_APPLICATION_ERROR(-20033, 'Data oceny poza semestrem ' || v_nazwa);
  END IF;

  IF UPDATING THEN
    IF :NEW.id_zapisu <> :OLD.id_zapisu THEN
      RAISE_APPLICATION_ERROR(-20031, 'Oceny nie mozna przeniesc do innego zapisu');
    END IF;
    IF :OLD.anulowana = 'T' THEN
      RAISE_APPLICATION_ERROR(-20031, 'Anulowanej oceny nie mozna zmieniac');
    END IF;
    IF pkg_szkola.powod_zmiany IS NULL THEN
      RAISE_APPLICATION_ERROR(-20031, 'Ocene mozna zmienic tylko z powodem, przez pakiet PKG_SZKOLA');
    END IF;
  END IF;
END trg_ocena_blokada;
/

SHOW ERRORS TRIGGER trg_ocena_blokada

CREATE OR REPLACE TRIGGER trg_semestr_blokada
BEFORE UPDATE OF status ON semestr
FOR EACH ROW
WHEN (OLD.status = 'ZAMKNIETY' AND NEW.status = 'OTWARTY')
BEGIN
  RAISE_APPLICATION_ERROR(-20032, 'Zamknietego semestru ' || :OLD.nazwa || ' nie mozna otworzyc');
END trg_semestr_blokada;
/

SHOW ERRORS TRIGGER trg_semestr_blokada

CREATE OR REPLACE TRIGGER trg_ocena_audyt
AFTER INSERT OR UPDATE ON ocena
FOR EACH ROW
DECLARE
  v_operacja audyt_ocen.operacja%TYPE;
  v_powod    audyt_ocen.powod%TYPE;
BEGIN
  IF INSERTING THEN
    v_operacja := 'INSERT';
    v_powod    := 'Wystawienie oceny';
  ELSE
    v_operacja := 'UPDATE';
    v_powod    := pkg_szkola.powod_zmiany;
    IF :OLD.anulowana = 'N' AND :NEW.anulowana = 'T' THEN
      v_powod := 'Anulowanie: ' || v_powod;
    END IF;
  END IF;

  INSERT INTO audyt_ocen (id_oceny, operacja, stara_wartosc, nowa_wartosc, powod)
  VALUES (:NEW.id_oceny, v_operacja, :OLD.wartosc, :NEW.wartosc, v_powod);
END trg_ocena_audyt;
/

SHOW ERRORS TRIGGER trg_ocena_audyt

-- przelicza srednie po zmianie ocen.
-- Trigger zlozony: w triggerze "FOR EACH ROW" nie mozna czytac tabeli OCENA
-- (blad "mutating table"), wiec zbieramy id zapisow i liczymy po calym poleceniu.
CREATE OR REPLACE TRIGGER trg_ocena_srednia
FOR INSERT OR UPDATE OF wartosc, waga, anulowana ON ocena
COMPOUND TRIGGER

  TYPE t_zapisy IS TABLE OF BOOLEAN INDEX BY PLS_INTEGER;
  v_zapisy t_zapisy;

  AFTER EACH ROW IS
  BEGIN
    v_zapisy(:NEW.id_zapisu) := TRUE;
  END AFTER EACH ROW;

  AFTER STATEMENT IS
    v_id PLS_INTEGER;
  BEGIN
    v_id := v_zapisy.FIRST;
    WHILE v_id IS NOT NULL LOOP
      przelicz_srednie(v_id);
      v_id := v_zapisy.NEXT(v_id);
    END LOOP;
    v_zapisy.DELETE;
  END AFTER STATEMENT;

END trg_ocena_srednia;
/

SHOW ERRORS TRIGGER trg_ocena_srednia
