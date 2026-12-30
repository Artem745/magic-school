BEGIN
  FOR u IN (SELECT id_ucznia FROM uczen WHERE haslo IS NULL) LOOP
    pkg_logowanie.ustaw_haslo('uczen', u.id_ucznia, 'Uczen2026!');
  END LOOP;

  FOR n IN (SELECT id_nauczyciela FROM nauczyciel WHERE haslo IS NULL) LOOP
    pkg_logowanie.ustaw_haslo('nauczyciel', n.id_nauczyciela, 'Nauczyciel2026!');
  END LOOP;

  COMMIT;
END;
/

PROMPT
PROMPT Konta z haslem
SELECT 'UCZEN' AS tabela, COUNT(haslo) AS z_haslem, COUNT(*) AS wszystkich FROM uczen
UNION ALL
SELECT 'NAUCZYCIEL', COUNT(haslo), COUNT(*) FROM nauczyciel;
