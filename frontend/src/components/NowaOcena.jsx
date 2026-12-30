import { useState } from 'react'
import { useDane, zFormularza } from '../hooks.js'

export default function NowaOcena({ idUcznia, zapisz }) {
  const zapisy = useDane(`/zapisy?id_ucznia=${idUcznia}`)
  const zaklecia = useDane('/zaklecia')
  const [idZapisu, setIdZapisu] = useState('')

  const otwarte = zapisy.dane.filter((z) => z.status_semestru === 'OTWARTY')
  const zapis = otwarte.find((z) => z.id === Number(idZapisu)) || otwarte[0]

  if (!zapis) return <p className="szary">Ten uczeń nie ma zapisu na Twój przedmiot w otwartym semestrze.</p>

  async function dodaj(e) {
    const dane = zFormularza(e)
    const formularz = e.target
    if (await zapisz('/oceny', 'POST', { ...dane, id_zapisu: zapis.id }, 'Wystawiono ocenę')) {
      formularz.reset()
    }
  }

  return (
    <form className="karta" onSubmit={dodaj}>
      <h2>Nowa ocena</h2>
      <label>Przedmiot
        <select value={zapis.id} onChange={(e) => setIdZapisu(e.target.value)}>
          {otwarte.map((z) => <option key={z.id} value={z.id}>{z.przedmiot}</option>)}
        </select>
      </label>
      <label>Ocena<input name="wartosc" type="number" min="1" max="6" step="0.5" required /></label>
      <label>Waga<input name="waga" type="number" min="1" max="5" defaultValue="1" required /></label>
      <label>Opis<input name="opis" /></label>
      <label>Zaklęcie (opcjonalnie)
        <select name="id_zaklecia">
          <option value="">brak</option>
          {zaklecia.dane
            .filter((z) => z.id_przedmiotu === zapis.id_przedmiotu)
            .map((z) => <option key={z.id} value={z.id}>{z.nazwa}</option>)}
        </select>
      </label>
      <button>Wystaw</button>
    </form>
  )
}
