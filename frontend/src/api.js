// Wszystkie zapytania do backendu ida przez te funkcje
const ADRES = import.meta.env.VITE_API_URL || 'http://localhost:8000'

export async function api(sciezka, metoda = 'GET', dane) {
  const uzytkownik = JSON.parse(localStorage.getItem('uzytkownik'))
  const naglowki = { 'Content-Type': 'application/json' }
  if (uzytkownik) naglowki.Authorization = `Bearer ${uzytkownik.token}`

  const odpowiedz = await fetch(ADRES + sciezka, {
    method: metoda,
    headers: naglowki,
    body: dane ? JSON.stringify(dane) : undefined,
  })
  const wynik = await odpowiedz.json().catch(() => ({}))

  if (odpowiedz.status === 401) {
    // token wygasl: wracamy do logowania
    localStorage.removeItem('uzytkownik')
    window.location.href = '/logowanie'
  }
  if (!odpowiedz.ok) {
    const tekst = typeof wynik.detail === 'string' ? wynik.detail : 'Niepoprawne dane w formularzu'
    throw new Error(tekst)
  }
  return wynik
}
