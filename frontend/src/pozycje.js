// Menu boczne: kto widzi ktora strone
const WSZYSCY = ['uczen', 'nauczyciel', 'administrator']
const PRACOWNICY = ['nauczyciel', 'administrator']

export const pozycje = [
  { adres: '/start', nazwa: 'Start', role: WSZYSCY },
  { adres: '/uczniowie', nazwa: 'Uczniowie', role: PRACOWNICY },
  { adres: '/nauczyciele', nazwa: 'Nauczyciele', role: WSZYSCY },
  { adres: '/przedmioty', nazwa: 'Przedmioty', role: WSZYSCY },
  { adres: '/oceny', nazwa: 'Oceny', role: WSZYSCY },
  { adres: '/zagrozeni', nazwa: 'Zagrożeni', role: PRACOWNICY },
  { adres: '/zaklecia', nazwa: 'Zaklęcia', role: WSZYSCY },
  { adres: '/raporty', nazwa: 'Raporty', role: PRACOWNICY },
  { adres: '/semestry', nazwa: 'Semestry', role: WSZYSCY },
  { adres: '/import', nazwa: 'Import ocen', role: ['administrator'] },
  { adres: '/haslo', nazwa: 'Hasło', role: WSZYSCY },
]