-- uruchamiane raz, przy tworzeniu bazy (jako SYS)
ALTER SESSION SET CONTAINER = FREEPDB1;
GRANT CREATE VIEW TO szkola;

CONNECT szkola/szkola123@//localhost:1521/FREEPDB1

@/sql/01_tables.sql
@/sql/02_dane_testowe.sql
@/sql/03_procedury.sql
@/sql/04_pkg_szkola.sql
@/sql/05_triggery.sql
@/sql/06_widoki.sql
@/sql/07_logowanie.sql

#ТУТ ПАРОЛІ ЄЄ