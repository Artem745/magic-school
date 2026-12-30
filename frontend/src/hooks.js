import { useEffect, useState } from 'react'
import { api } from './api.js'

// Pobiera dane z backendu. odswiez() pobiera je jeszcze raz.
export function useDane(sciezka) {
  const [dane, setDane] = useState([])
  const [blad, setBlad] = useState('')
  const [wersja, setWersja] = useState(0)

  useEffect(() => {
    if (!sciezka) return
    let aktualne = true // zeby stara odpowiedz nie nadpisala nowej
    api(sciezka)
      .then((wynik) => { if (aktualne) { setDane(wynik); setBlad('') } })
      .catch((e) => { if (aktualne) { setDane([]); setBlad(e.message) } })
    return () => { aktualne = false }
  }, [sciezka, wersja])

  return { dane, blad, odswiez: () => setWersja((w) => w + 1) }
}

// Do zapisywania: trzyma komunikat o sukcesie albo bledzie
export function useAkcja() {
  const [komunikat, setKomunikat] = useState(null)

  async function wykonaj(funkcja, tekstSukcesu) {
    setKomunikat(null)
    try {
      await funkcja()
      setKomunikat({ typ: 'sukces', tekst: tekstSukcesu })
      return true
    } catch (e) {
      setKomunikat({ typ: 'blad', tekst: e.message })
      return false
    }
  }

  return { komunikat, wykonaj }
}

// Zamienia pola formularza na obiekt, puste pole = null
export function zFormularza(zdarzenie) {
  zdarzenie.preventDefault()
  const pola = Object.fromEntries(new FormData(zdarzenie.target))
  for (const nazwa in pola) if (pola[nazwa] === '') pola[nazwa] = null
  return pola
}
