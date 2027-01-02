SET FEEDBACK OFF
SET DEFINE OFF

INSERT INTO nauczyciel (imie, nazwisko, email, tytul, data_zatrudnienia)
VALUES ('Albus', 'Dumbledore', 'a.dumbledore@szkola-magii.test', 'prof.', DATE '1956-09-01');
INSERT INTO nauczyciel (imie, nazwisko, email, tytul, data_zatrudnienia)
VALUES ('Minerva', 'McGonagall', 'm.mcgonagall@szkola-magii.test', 'prof.', DATE '1956-09-01');
INSERT INTO nauczyciel (imie, nazwisko, email, tytul, data_zatrudnienia)
VALUES ('Severus', 'Snape', 's.snape@szkola-magii.test', 'prof.', DATE '1981-09-01');
INSERT INTO nauczyciel (imie, nazwisko, email, tytul, data_zatrudnienia)
VALUES ('Filius', 'Flitwick', 'f.flitwick@szkola-magii.test', 'prof.', DATE '1960-09-01');
INSERT INTO nauczyciel (imie, nazwisko, email, tytul, data_zatrudnienia)
VALUES ('Pomona', 'Sprout', 'p.sprout@szkola-magii.test', 'prof.', DATE '1962-09-01');
INSERT INTO nauczyciel (imie, nazwisko, email, tytul, data_zatrudnienia)
VALUES ('Rubeus', 'Hagrid', 'r.hagrid@szkola-magii.test', 'mgr', DATE '1993-09-01');
INSERT INTO nauczyciel (imie, nazwisko, email, tytul, data_zatrudnienia)
VALUES ('Sybilla', 'Trelawney', 's.trelawney@szkola-magii.test', 'prof.', DATE '1980-09-01');
INSERT INTO nauczyciel (imie, nazwisko, email, tytul, data_zatrudnienia)
VALUES ('Remus', 'Lupin', 'r.lupin@szkola-magii.test', 'mgr', DATE '1993-09-01');
INSERT INTO nauczyciel (imie, nazwisko, email, tytul, data_zatrudnienia)
VALUES ('Gilderoy', 'Lockhart', 'g.lockhart@szkola-magii.test', 'mgr', DATE '1992-09-01');
INSERT INTO nauczyciel (imie, nazwisko, email, tytul, data_zatrudnienia)
VALUES ('Horacy', 'Slughorn', 'h.slughorn@szkola-magii.test', 'prof.', DATE '1970-09-01');
INSERT INTO nauczyciel (imie, nazwisko, email, tytul, data_zatrudnienia)
VALUES ('Dolores', 'Umbridge', 'd.umbridge@szkola-magii.test', 'mgr', DATE '1995-09-01');
INSERT INTO nauczyciel (imie, nazwisko, email, tytul, data_zatrudnienia)
VALUES ('Cuthbert', 'Binns', 'c.binns@szkola-magii.test', 'prof.', DATE '1950-09-01');

INSERT INTO administrator (imie, nazwisko, email)
VALUES ('Administrator', 'Systemu', 'admin@szkola-magii.test');
INSERT INTO administrator (imie, nazwisko, email)
VALUES ('Administrator', 'Systemu', 'admin1@szkola-magii.test');

INSERT INTO dom (nazwa, herb, id_opiekuna, rok_zalozenia)
VALUES ('Gryffindor', 'lew',
        (SELECT id_nauczyciela FROM nauczyciel WHERE email = 'm.mcgonagall@szkola-magii.test'), 993);
INSERT INTO dom (nazwa, herb, id_opiekuna, rok_zalozenia)
VALUES ('Slytherin', 'waz',
        (SELECT id_nauczyciela FROM nauczyciel WHERE email = 's.snape@szkola-magii.test'), 993);
INSERT INTO dom (nazwa, herb, id_opiekuna, rok_zalozenia)
VALUES ('Ravenclaw', 'orzel',
        (SELECT id_nauczyciela FROM nauczyciel WHERE email = 'f.flitwick@szkola-magii.test'), 993);
INSERT INTO dom (nazwa, herb, id_opiekuna, rok_zalozenia)
VALUES ('Hufflepuff', 'borsuk',
        (SELECT id_nauczyciela FROM nauczyciel WHERE email = 'p.sprout@szkola-magii.test'), 993);

INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Harry', 'Potter', DATE '2011-06-08', 5, (SELECT id_domu FROM dom WHERE nazwa = 'Gryffindor'), 'harry.potter@szkola-magii.test');
INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Hermiona', 'Granger', DATE '2011-11-15', 5, (SELECT id_domu FROM dom WHERE nazwa = 'Gryffindor'), 'hermiona.granger@szkola-magii.test');
INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Ron', 'Weasley', DATE '2011-04-22', 5, (SELECT id_domu FROM dom WHERE nazwa = 'Gryffindor'), 'ron.weasley@szkola-magii.test');
INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Ginny', 'Weasley', DATE '2012-09-02', 4, (SELECT id_domu FROM dom WHERE nazwa = 'Gryffindor'), 'ginny.weasley@szkola-magii.test');
INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Neville', 'Longbottom', DATE '2011-02-09', 5, (SELECT id_domu FROM dom WHERE nazwa = 'Gryffindor'), 'neville.longbottom@szkola-magii.test');

INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Draco', 'Malfoy', DATE '2011-07-16', 5, (SELECT id_domu FROM dom WHERE nazwa = 'Slytherin'), 'draco.malfoy@szkola-magii.test');
INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Pansy', 'Parkinson', DATE '2011-12-23', 5, (SELECT id_domu FROM dom WHERE nazwa = 'Slytherin'), 'pansy.parkinson@szkola-magii.test');
INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Blaise', 'Zabini', DATE '2011-05-03', 5, (SELECT id_domu FROM dom WHERE nazwa = 'Slytherin'), 'blaise.zabini@szkola-magii.test');
INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Theodore', 'Nott', DATE '2011-10-10', 5, (SELECT id_domu FROM dom WHERE nazwa = 'Slytherin'), 'theodore.nott@szkola-magii.test');
INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Tom', 'Riddle', DATE '2010-03-17', 6, (SELECT id_domu FROM dom WHERE nazwa = 'Slytherin'), 'tom.riddle@szkola-magii.test');

INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Luna', 'Lovegood', DATE '2012-08-24', 4, (SELECT id_domu FROM dom WHERE nazwa = 'Ravenclaw'), 'luna.lovegood@szkola-magii.test');
INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Cho', 'Chang', DATE '2011-01-04', 5, (SELECT id_domu FROM dom WHERE nazwa = 'Ravenclaw'), 'cho.chang@szkola-magii.test');
INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Padma', 'Patil', DATE '2011-06-11', 5, (SELECT id_domu FROM dom WHERE nazwa = 'Ravenclaw'), 'padma.patil@szkola-magii.test');
INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Michael', 'Corner', DATE '2011-11-18', 5, (SELECT id_domu FROM dom WHERE nazwa = 'Ravenclaw'), 'michael.corner@szkola-magii.test');
INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Terry', 'Boot', DATE '2011-04-25', 5, (SELECT id_domu FROM dom WHERE nazwa = 'Ravenclaw'), 'terry.boot@szkola-magii.test');

INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Cedric', 'Diggory', DATE '2010-09-05', 6, (SELECT id_domu FROM dom WHERE nazwa = 'Hufflepuff'), 'cedric.diggory@szkola-magii.test');
INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Newt', 'Scamander', DATE '2010-02-12', 6, (SELECT id_domu FROM dom WHERE nazwa = 'Hufflepuff'), 'newt.scamander@szkola-magii.test');
INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Nymphadora', 'Tonks', DATE '2009-07-19', 7, (SELECT id_domu FROM dom WHERE nazwa = 'Hufflepuff'), 'nymphadora.tonks@szkola-magii.test');
INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Ernie', 'Macmillan', DATE '2011-12-26', 5, (SELECT id_domu FROM dom WHERE nazwa = 'Hufflepuff'), 'ernie.macmillan@szkola-magii.test');
INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Hannah', 'Abbott', DATE '2011-05-06', 5, (SELECT id_domu FROM dom WHERE nazwa = 'Hufflepuff'), 'hannah.abbott@szkola-magii.test');

INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Dennis', 'Creevey', DATE '2015-10-13', 1, (SELECT id_domu FROM dom WHERE nazwa = 'Gryffindor'), 'dennis.creevey@szkola-magii.test');
INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Lavender', 'Brown', DATE '2014-03-20', 2, (SELECT id_domu FROM dom WHERE nazwa = 'Gryffindor'), 'lavender.brown@szkola-magii.test');
INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Seamus', 'Finnigan', DATE '2013-08-27', 3, (SELECT id_domu FROM dom WHERE nazwa = 'Gryffindor'), 'seamus.finnigan@szkola-magii.test');

INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Gregory', 'Goyle', DATE '2015-01-07', 1, (SELECT id_domu FROM dom WHERE nazwa = 'Slytherin'), 'gregory.goyle@szkola-magii.test');
INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Vincent', 'Crabbe', DATE '2014-06-14', 2, (SELECT id_domu FROM dom WHERE nazwa = 'Slytherin'), 'vincent.crabbe@szkola-magii.test');
INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Millicent', 'Bulstrode', DATE '2013-11-21', 3, (SELECT id_domu FROM dom WHERE nazwa = 'Slytherin'), 'millicent.bulstrode@szkola-magii.test');

INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Lisa', 'Turpin', DATE '2015-04-01', 1, (SELECT id_domu FROM dom WHERE nazwa = 'Ravenclaw'), 'lisa.turpin@szkola-magii.test');
INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Anthony', 'Goldstein', DATE '2014-09-08', 2, (SELECT id_domu FROM dom WHERE nazwa = 'Ravenclaw'), 'anthony.goldstein@szkola-magii.test');
INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Marietta', 'Edgecombe', DATE '2013-02-15', 3, (SELECT id_domu FROM dom WHERE nazwa = 'Ravenclaw'), 'marietta.edgecombe@szkola-magii.test');

INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Susan', 'Bones', DATE '2015-07-22', 1, (SELECT id_domu FROM dom WHERE nazwa = 'Hufflepuff'), 'susan.bones@szkola-magii.test');
INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Justin', 'Finch-Fletchley', DATE '2014-12-02', 2, (SELECT id_domu FROM dom WHERE nazwa = 'Hufflepuff'), 'justin.finch-fletchley@szkola-magii.test');
INSERT INTO uczen (imie, nazwisko, data_urodzenia, rok_nauki, id_domu, email)
VALUES ('Zacharias', 'Smith', DATE '2013-05-09', 3, (SELECT id_domu FROM dom WHERE nazwa = 'Hufflepuff'), 'zacharias.smith@szkola-magii.test');

INSERT INTO semestr (nazwa, data_od, data_do, status)
VALUES ('Lato 2026', DATE '2026-02-15', DATE '2026-06-30', 'ZAMKNIETY');
INSERT INTO semestr (nazwa, data_od, data_do, status)
VALUES ('Zima 2026/27', DATE '2026-10-01', DATE '2027-02-14', 'OTWARTY');

INSERT INTO przedmiot (kod, nazwa, id_nauczyciela, rok_nauki, opis)
VALUES ('ZAK101', 'Zaklecia podstawowe', (SELECT id_nauczyciela FROM nauczyciel WHERE email = 'f.flitwick@szkola-magii.test'), 1,
        'Nauka podstawowych zaklec i prawidlowego uzywania rozdzki.');
INSERT INTO przedmiot (kod, nazwa, id_nauczyciela, rok_nauki, opis)
VALUES ('ELI101', 'Eliksiry', (SELECT id_nauczyciela FROM nauczyciel WHERE email = 's.snape@szkola-magii.test'), 1,
        'Poznawanie skladnikow i przygotowywanie prostych eliksirow.');
INSERT INTO przedmiot (kod, nazwa, id_nauczyciela, rok_nauki, opis)
VALUES ('HIS101', 'Historia magii', (SELECT id_nauczyciela FROM nauczyciel WHERE email = 'c.binns@szkola-magii.test'), 1,
        'Najwazniejsze wydarzenia z historii swiata czarodziejow.');
INSERT INTO przedmiot (kod, nazwa, id_nauczyciela, rok_nauki, opis)
VALUES ('TRA201', 'Transmutacja', (SELECT id_nauczyciela FROM nauczyciel WHERE email = 'm.mcgonagall@szkola-magii.test'), 2,
        'Podstawy zmiany jednych przedmiotow w inne.');
INSERT INTO przedmiot (kod, nazwa, id_nauczyciela, rok_nauki, opis)
VALUES ('ZIE201', 'Zielarstwo', (SELECT id_nauczyciela FROM nauczyciel WHERE email = 'p.sprout@szkola-magii.test'), 2,
        'Nauka o magicznych roslinach i ich wlasciwosciach.');
INSERT INTO przedmiot (kod, nazwa, id_nauczyciela, rok_nauki, opis)
VALUES ('AST201', 'Astronomia', (SELECT id_nauczyciela FROM nauczyciel WHERE email = 'a.dumbledore@szkola-magii.test'), 2,
        'Obserwacja gwiazd, planet i innych cial niebieskich.');
INSERT INTO przedmiot (kod, nazwa, id_nauczyciela, rok_nauki, opis)
VALUES ('OMS301', 'Opieka nad magicznymi stworzeniami', (SELECT id_nauczyciela FROM nauczyciel WHERE email = 'r.hagrid@szkola-magii.test'), 3,
        'Poznawanie magicznych zwierzat i zasad opieki nad nimi.');
INSERT INTO przedmiot (kod, nazwa, id_nauczyciela, rok_nauki, opis)
VALUES ('WRO301', 'Wrozbiarstwo', (SELECT id_nauczyciela FROM nauczyciel WHERE email = 's.trelawney@szkola-magii.test'), 3,
        'Poznawanie metod przepowiadania przyszlosci.');
INSERT INTO przedmiot (kod, nazwa, id_nauczyciela, rok_nauki, opis)
VALUES ('RUN301', 'Starozytne runy', (SELECT id_nauczyciela FROM nauczyciel WHERE email = 'a.dumbledore@szkola-magii.test'), 3,
        'Nauka odczytywania i rozumienia starozytnych symboli.');
INSERT INTO przedmiot (kod, nazwa, id_nauczyciela, rok_nauki, opis)
VALUES ('OPC401', 'Obrona podstawowa', (SELECT id_nauczyciela FROM nauczyciel WHERE email = 'g.lockhart@szkola-magii.test'), 4,
        'Podstawy obrony przed niebezpiecznymi stworzeniami i zakleciami.');
INSERT INTO przedmiot (kod, nazwa, id_nauczyciela, rok_nauki, opis)
VALUES ('ZAK401', 'Zaklecia bojowe', (SELECT id_nauczyciela FROM nauczyciel WHERE email = 'f.flitwick@szkola-magii.test'), 4,
        'Zaklecia ataku i obrony stosowane w pojedynkach.');
INSERT INTO przedmiot (kod, nazwa, id_nauczyciela, rok_nauki, opis)
VALUES ('ELI401', 'Eliksiry zaawansowane', (SELECT id_nauczyciela FROM nauczyciel WHERE email = 'h.slughorn@szkola-magii.test'), 4,
        'Przygotowywanie bardziej skomplikowanych eliksirow.');
INSERT INTO przedmiot (kod, nazwa, id_nauczyciela, rok_nauki, opis)
VALUES ('OPC501', 'Obrona przed czarna magia', (SELECT id_nauczyciela FROM nauczyciel WHERE email = 'd.umbridge@szkola-magii.test'), 5,
        'Przygotowanie do egzaminu OWUTEM z obrony.');
INSERT INTO przedmiot (kod, nazwa, id_nauczyciela, rok_nauki, opis)
VALUES ('TRA501', 'Transmutacja zaawansowana', (SELECT id_nauczyciela FROM nauczyciel WHERE email = 'm.mcgonagall@szkola-magii.test'), 5,
        'Trudniejsze przemiany i cwiczenia praktyczne.');
INSERT INTO przedmiot (kod, nazwa, id_nauczyciela, rok_nauki, opis)
VALUES ('ELI501', 'Eliksiry lecznicze', (SELECT id_nauczyciela FROM nauczyciel WHERE email = 's.snape@szkola-magii.test'), 5,
        'Receptury eliksirow leczniczych i technik ich przygotowania.');
INSERT INTO przedmiot (kod, nazwa, id_nauczyciela, rok_nauki, opis)
VALUES ('OPC601', 'Obrona praktyczna', (SELECT id_nauczyciela FROM nauczyciel WHERE email = 'r.lupin@szkola-magii.test'), 6,
        'Cwiczenia obronne i poznawanie trudniejszych zaklec.');
INSERT INTO przedmiot (kod, nazwa, id_nauczyciela, rok_nauki, opis)
VALUES ('ZIE601', 'Zielarstwo magiczne', (SELECT id_nauczyciela FROM nauczyciel WHERE email = 'p.sprout@szkola-magii.test'), 6,
        'Poznawanie rzadkich gatunkow magicznych roslin.');
INSERT INTO przedmiot (kod, nazwa, id_nauczyciela, rok_nauki, opis)
VALUES ('ZAK601', 'Zaklecia zaawansowane', (SELECT id_nauczyciela FROM nauczyciel WHERE email = 'f.flitwick@szkola-magii.test'), 6,
        'Poznawanie specjalistycznych zaklec.');
INSERT INTO przedmiot (kod, nazwa, id_nauczyciela, rok_nauki, opis)
VALUES ('MOC701', 'Magia ochronna', (SELECT id_nauczyciela FROM nauczyciel WHERE email = 'a.dumbledore@szkola-magii.test'), 7,
        'Przygotowanie do egzaminow koncowych i praktyczne cwiczenia ochronne.');
INSERT INTO przedmiot (kod, nazwa, id_nauczyciela, rok_nauki, opis)
VALUES ('ALC701', 'Alchemia', (SELECT id_nauczyciela FROM nauczyciel WHERE email = 'h.slughorn@szkola-magii.test'), 7,
        'Przemiany substancji i poszukiwanie magicznych esencji.');
INSERT INTO przedmiot (kod, nazwa, id_nauczyciela, rok_nauki, opis)
VALUES ('HIS701', 'Historia magii nowozytnej', (SELECT id_nauczyciela FROM nauczyciel WHERE email = 'c.binns@szkola-magii.test'), 7,
        'Najnowsze wydarzenia z historii czarodziejow.');

INSERT INTO ewidencja (kategoria, poziom_dostepu, opis)
VALUES ('Uroki', 'PODSTAWOWY', 'Proste zaklecia codziennego uzywania');
INSERT INTO ewidencja (kategoria, poziom_dostepu, opis)
VALUES ('Transmutacje', 'ZAAWANSOWANY', 'Zmiana ksztaltu i materii');
INSERT INTO ewidencja (kategoria, poziom_dostepu, opis)
VALUES ('Klatwy', 'ZAKAZANY', 'Tylko do nauki obrony, pod nadzorem nauczyciela');

INSERT INTO zaklecie (nazwa, inkantacja, poziom_trudnosci, id_ewidencji, id_przedmiotu)
VALUES ('Lumos', 'Lumos', 1,
        (SELECT id_ewidencji FROM ewidencja WHERE kategoria = 'Uroki'),
        (SELECT id_przedmiotu FROM przedmiot WHERE kod = 'ZAK101'));
INSERT INTO zaklecie (nazwa, inkantacja, poziom_trudnosci, id_ewidencji, id_przedmiotu)
VALUES ('Wingardium Leviosa', 'Wingardium Leviosa', 2,
        (SELECT id_ewidencji FROM ewidencja WHERE kategoria = 'Uroki'),
        (SELECT id_przedmiotu FROM przedmiot WHERE kod = 'ZAK101'));
INSERT INTO zaklecie (nazwa, inkantacja, poziom_trudnosci, id_ewidencji, id_przedmiotu)
VALUES ('Protego', 'Protego', 4,
        (SELECT id_ewidencji FROM ewidencja WHERE kategoria = 'Uroki'),
        (SELECT id_przedmiotu FROM przedmiot WHERE kod = 'ZAK401'));
INSERT INTO zaklecie (nazwa, inkantacja, poziom_trudnosci, id_ewidencji, id_przedmiotu)
VALUES ('Expelliarmus', 'Expelliarmus', 4,
        (SELECT id_ewidencji FROM ewidencja WHERE kategoria = 'Uroki'),
        (SELECT id_przedmiotu FROM przedmiot WHERE kod = 'ZAK401'));
INSERT INTO zaklecie (nazwa, inkantacja, poziom_trudnosci, id_ewidencji, id_przedmiotu)
VALUES ('Riddikulus', 'Riddikulus', 5,
        (SELECT id_ewidencji FROM ewidencja WHERE kategoria = 'Uroki'),
        (SELECT id_przedmiotu FROM przedmiot WHERE kod = 'OPC601'));
INSERT INTO zaklecie (nazwa, inkantacja, poziom_trudnosci, id_ewidencji, id_przedmiotu)
VALUES ('Expecto Patronum', 'Expecto Patronum', 8,
        (SELECT id_ewidencji FROM ewidencja WHERE kategoria = 'Uroki'),
        (SELECT id_przedmiotu FROM przedmiot WHERE kod = 'OPC601'));
INSERT INTO zaklecie (nazwa, inkantacja, poziom_trudnosci, id_ewidencji, id_przedmiotu)
VALUES ('Vera Verto', 'Vera Verto', 5,
        (SELECT id_ewidencji FROM ewidencja WHERE kategoria = 'Transmutacje'),
        (SELECT id_przedmiotu FROM przedmiot WHERE kod = 'TRA501'));
INSERT INTO zaklecie (nazwa, inkantacja, poziom_trudnosci, id_ewidencji, id_przedmiotu)
VALUES ('Petrificus Totalus', 'Petrificus Totalus', 6,
        (SELECT id_ewidencji FROM ewidencja WHERE kategoria = 'Klatwy'),
        (SELECT id_przedmiotu FROM przedmiot WHERE kod = 'OPC501'));
INSERT INTO zaklecie (nazwa, inkantacja, poziom_trudnosci, id_zaklecia_bazowego, id_ewidencji, id_przedmiotu)
VALUES ('Lumos Maxima', 'Lumos Maxima', 3,
        (SELECT id_zaklecia FROM zaklecie WHERE nazwa = 'Lumos'),
        (SELECT id_ewidencji FROM ewidencja WHERE kategoria = 'Uroki'),
        (SELECT id_przedmiotu FROM przedmiot WHERE kod = 'ZAK101'));
INSERT INTO zaklecie (nazwa, inkantacja, poziom_trudnosci, id_zaklecia_bazowego, id_ewidencji, id_przedmiotu)
VALUES ('Protego Maxima', 'Protego Maxima', 7,
        (SELECT id_zaklecia FROM zaklecie WHERE nazwa = 'Protego'),
        (SELECT id_ewidencji FROM ewidencja WHERE kategoria = 'Uroki'),
        (SELECT id_przedmiotu FROM przedmiot WHERE kod = 'ZAK601'));

INSERT INTO zapis (id_ucznia, id_przedmiotu, id_semestru, data_zapisu)
SELECT u.id_ucznia, p.id_przedmiotu, s.id_semestru, s.data_od
FROM uczen u
JOIN przedmiot p ON p.rok_nauki = u.rok_nauki
JOIN semestr s   ON s.nazwa = 'Zima 2026/27';

INSERT INTO zapis (id_ucznia, id_przedmiotu, id_semestru, data_zapisu)
SELECT u.id_ucznia, p.id_przedmiotu, s.id_semestru, s.data_od
FROM uczen u
JOIN przedmiot p ON p.rok_nauki = u.rok_nauki - 1
JOIN semestr s   ON s.nazwa = 'Lato 2026'
WHERE u.rok_nauki >= 2;

INSERT INTO ocena (id_zapisu, wartosc, waga, opis, data_wystawienia)
SELECT z.id_zapisu,
       MOD(z.id_ucznia * 7 + z.id_przedmiotu * 3 + n.nr * 5, 6) + 1,
       n.nr,
       CASE n.nr WHEN 1 THEN 'Kartkowka' WHEN 2 THEN 'Praca domowa' ELSE 'Sprawdzian' END,
       s.data_od + n.nr * 20
FROM zapis z
JOIN semestr s ON s.id_semestru = z.id_semestru
CROSS JOIN (SELECT LEVEL AS nr FROM dual CONNECT BY LEVEL <= 3) n;

INSERT INTO ocena (id_zapisu, id_zaklecia, wartosc, waga, opis, data_wystawienia)
SELECT z.id_zapisu,
       (SELECT id_zaklecia FROM zaklecie WHERE nazwa = 'Petrificus Totalus'),
       MOD(z.id_ucznia, 5) + 2,
       2,
       'Pokaz zaklecia: Petrificus Totalus',
       DATE '2026-11-20'
FROM zapis z
JOIN przedmiot p ON p.id_przedmiotu = z.id_przedmiotu
JOIN semestr s   ON s.id_semestru = z.id_semestru
WHERE p.kod = 'OPC501'
  AND s.nazwa = 'Zima 2026/27';

UPDATE ocena SET anulowana = 'T'
WHERE id_oceny = (SELECT MIN(id_oceny) FROM ocena);

UPDATE zapis z
SET srednia = (SELECT ROUND(SUM(o.wartosc * o.waga) / SUM(o.waga), 2)
               FROM ocena o
               WHERE o.id_zapisu = z.id_zapisu
                 AND o.anulowana = 'N');

UPDATE uczen u
SET srednia_ogolna = (SELECT ROUND(AVG(z.srednia), 2)
                      FROM zapis z
                      JOIN semestr s ON s.id_semestru = z.id_semestru
                      WHERE z.id_ucznia = u.id_ucznia
                        AND s.status = 'OTWARTY');

-- INSERT INTO ocena_import (id_zapisu, wartosc, data_wystawienia)
-- SELECT MIN(id_zapisu), 5, DATE '2026-12-01' FROM zapis;
-- INSERT INTO ocena_import (id_zapisu, wartosc, data_wystawienia)
-- SELECT MAX(id_zapisu), 4.5, DATE '2026-12-01' FROM zapis;
-- INSERT INTO ocena_import (id_zapisu, wartosc, data_wystawienia)
-- SELECT MAX(id_zapisu), 7, DATE '2026-12-01' FROM zapis;

COMMIT;

SET FEEDBACK ON

PROMPT
PROMPT Liczba wierszy w tabelach
SELECT 'NAUCZYCIEL' AS tabela, COUNT(*) AS wierszy FROM nauczyciel
UNION ALL SELECT 'DOM',          COUNT(*) FROM dom
UNION ALL SELECT 'UCZEN',        COUNT(*) FROM uczen
UNION ALL SELECT 'SEMESTR',      COUNT(*) FROM semestr
UNION ALL SELECT 'PRZEDMIOT',    COUNT(*) FROM przedmiot
UNION ALL SELECT 'ZAPIS',        COUNT(*) FROM zapis
UNION ALL SELECT 'EWIDENCJA',    COUNT(*) FROM ewidencja
UNION ALL SELECT 'ZAKLECIE',     COUNT(*) FROM zaklecie
UNION ALL SELECT 'OCENA',        COUNT(*) FROM ocena
UNION ALL SELECT 'AUDYT_OCEN',   COUNT(*) FROM audyt_ocen
UNION ALL SELECT 'OCENA_IMPORT', COUNT(*) FROM ocena_import;
