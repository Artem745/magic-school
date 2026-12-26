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
