# Szkoła Magii — frontend demonstracyjny

Frontend React + Vite w języku polskim. Zawiera widoki ucznia i nauczyciela, przykładowe dane oraz formularz demonstracyjnego wystawiania ocen.

## Uruchomienie

Wymagany Node.js (LTS).

```bash
npm install
npm run dev
```

Otwórz adres pokazany przez Vite (zwykle http://localhost:5173).

## Logowanie demonstracyjne

Na ekranie logowania wybierz rolę **Uczeń** albo **Nauczyciel**, a następnie wpisz dowolny login i hasło. To wyłącznie tryb demonstracyjny — nie jest to prawdziwa autoryzacja.

- Uczeń: widzi własny pulpit, oceny, przedmioty, zapisy, domy i zaklęcia.
- Nauczyciel: widzi pulpit nauczyciela, listę uczniów, przedmioty, oceny, domy i zaklęcia. Może dodać ocenę; zmiana jest na razie przechowywana w stanie aplikacji.

## Struktura danych i integracja z backendem

Widoki przygotowano pod tabele Oracle z projektu: `UCZEN`, `DOM`, `NAUCZYCIEL`, `PRZEDMIOT`, `ZAPIS`, `SEMESTR`, `OCENA`, `ZAKLECIE`, `EWIDENCJA` oraz `AUDYT_OCEN` / `OCENA_IMPORT` w zakresie dalszej rozbudowy.

W planie projektu backend to **Python + FastAPI**, a nie NestJS. Frontend powinien później wywoływać REST API. W planie są m.in. endpointy:

- `POST /uczniowie`
- `POST /oceny`
- `POST /uczniowie/{id}/zaklecia`
- `GET /domy/{id}/raport`
- `GET /uczniowie/{id}/zagrozenie`
- `POST /semestry/{id}/zamkniecie`
- `POST /oceny/import`

Dokładne nazwy pól i formaty odpowiedzi trzeba uzgodnić z osobą piszącą FastAPI. Dane logowania i role (`UCZEN` / `NAUCZYCIEL`) nie są częścią przesłanego DDL — prawdziwe logowanie wymaga osobnego uzgodnienia z backendem i odpowiedniej tabeli/rozwiązania po stronie bazy. Uprawnienia muszą być sprawdzane przez backend, nie tylko ukrywane w React.

## Ważne

Wszystkie wpisy widoczne w tej wersji są przykładowe. Nie są pobierane z Oracle ani zapisywane trwale. Nie należy traktować demonstracyjnego przełączania roli jako zabezpieczenia.
