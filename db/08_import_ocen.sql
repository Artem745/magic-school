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
  TYPE t_id      IS TABLE OF ocena_import.id_importu%TYPE INDEX BY PLS_INTEGER;
  TYPE t_blad    IS TABLE OF ocena_import.blad%TYPE INDEX BY PLS_INTEGER;
  TYPE t_zapisy  IS TABLE OF BOOLEAN INDEX BY PLS_INTEGER;

  v_wiersze    t_wiersze;
  v_bledy      t_blad;
  v_dobre_id   t_id;
  v_bledne_id  t_id;
  v_opisy      t_blad;
  v_zapisy     t_zapisy;
  v_nr         PLS_INTEGER;
  v_kod        PLS_INTEGER;
  v_bledow     PLS_INTEGER := 0;

  e_bledy_forall EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_bledy_forall, -24381);
BEGIN
  p_zaimportowano := 0;

  OPEN c_import;
  LOOP
    FETCH c_import BULK COLLECT INTO v_wiersze LIMIT c_partia;
    EXIT WHEN v_wiersze.COUNT = 0;

    v_bledy.DELETE;
    v_dobre_id.DELETE;
    v_bledne_id.DELETE;
    v_opisy.DELETE;
    v_zapisy.DELETE;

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
                             ELSE SQLERRM(-v_kod)
                           END;
        END LOOP;
    END;

    FOR i IN 1 .. v_wiersze.COUNT LOOP
      IF v_bledy.EXISTS(i) THEN
        v_bledne_id(v_bledne_id.COUNT + 1) := v_wiersze(i).id_importu;
        v_opisy(v_opisy.COUNT + 1)         := v_bledy(i);
      ELSE
        v_dobre_id(v_dobre_id.COUNT + 1) := v_wiersze(i).id_importu;
        v_zapisy(v_wiersze(i).id_zapisu) := TRUE;
      END IF;
    END LOOP;

    FORALL i IN 1 .. v_dobre_id.COUNT
      DELETE FROM ocena_import WHERE id_importu = v_dobre_id(i);

    FORALL i IN 1 .. v_bledne_id.COUNT
      UPDATE ocena_import SET blad = v_opisy(i) WHERE id_importu = v_bledne_id(i);

    IF v_bledy.COUNT > 0 THEN
      v_nr := v_zapisy.FIRST;
      WHILE v_nr IS NOT NULL LOOP
        przelicz_srednie(v_nr);
        v_nr := v_zapisy.NEXT(v_nr);
      END LOOP;
    END IF;

    p_zaimportowano := p_zaimportowano + v_dobre_id.COUNT;
    v_bledow        := v_bledow + v_bledne_id.COUNT;
  END LOOP;
  CLOSE c_import;

  DBMS_OUTPUT.PUT_LINE('Zaimportowano: ' || p_zaimportowano || ', odrzucono: ' || v_bledow);
END import_ocen;
/

SHOW ERRORS PROCEDURE import_ocen
