-- uruchamiane raz, przy tworzeniu bazy (jako SYS)
ALTER SESSION SET CONTAINER = FREEPDB1;
GRANT CREATE VIEW TO szkola;

CONNECT szkola/szkola123@//localhost:1521/FREEPDB1

@/sql/01_tables.sql
@/sql/02_dane_testowe.sql
@/sql/03_widoki.sql
@/sql/04_procedury.sql
@/sql/05_pkg_szkola.sql
@/sql/06_triggery.sql
@/sql/07_trg_srednia.sql
@/sql/08_import_ocen.sql
@/sql/09_widoki_ostrzezenia.sql
@/sql/10_logowanie.sql
@/sql/11_hasla_testowe.sql
@/sql/12_widoki_api.sql