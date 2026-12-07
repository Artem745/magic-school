# Szkoła Magii - Dzienniczek Ucznia i Oceny

Projekt na przedmiot Bazy danych 2. Baza Oracle z dzienniczkiem szkoły magii: uczniowie, domy, przedmioty, zaklęcia i oceny. Cała logika (średnie, blokady zmian, zagrożenie ucznia) ma być w bazie. Backend i frontend tylko ją wywołują.

## Zespół

| Osoba | Zajmuje się |
| --- | --- |
| Bohdan Kudrenko | baza danych |
| Artem Pavlovskyi | backend |
| Viktoriia Manko | frontend i Docker |

## Technologie

- Oracle + PL/SQL (w Dockerze)
- Python + FastAPI
- React
- Docker i docker-compose
- Git + GitHub

## Schemat ERD

Baza ma 11 tabel: DOM, UCZEN, NAUCZYCIEL, PRZEDMIOT, SEMESTR, ZAPIS, OCENA, AUDYT_OCEN, ZAKLECIE, EWIDENCJA i pomocnicza OCENA_IMPORT.

![Schemat ERD](docs/erd.png)

`docs/erd.png`.

## Struktura repozytorium

```
db/                 skrypty SQL
backend/            FastAPI
frontend/           React
docs/               schemat ERD
docker-compose.yml
```

## Stan prac

- [x] temat, stack, repozytorium, schemat ERD
- [ ] skrypty SQL (tabele, dane testowe)
- [ ] procedury (3.0)
- [ ] backend i frontend (3.5)
- [ ] triggery, pakiet i funkcja (4.0)
- [ ] import, wyjątki, docker-compose i testy (5.0)
