import { api } from '../api.js'
import Komunikat from '../components/Komunikat.jsx'
import Tabela from '../components/Tabela.jsx'
import { useAkcja, useDane, zFormularza } from '../hooks.js'

export default function Zaklecia({ uzytkownik }) {
  const zaklecia = useDane('/zaklecia')
  const kategorie = useDane('/kategorie')
  const przedmioty = useDane('/przedmioty')
  const { komunikat, wykonaj } = useAkcja()

  const mojePrzedmioty = przedmioty.dane.filter((p) => p.id_nauczyciela === uzytkownik.id)

  async function dodaj(e) {
    const dane = zFormularza(e)
    const formularz = e.target
    if (await wykonaj(() => api('/zaklecia', 'POST', dane), 'Dodano zaklęcie')) {
      formularz.reset()
      zaklecia.odswiez()
    }
  }

  return (
    <>
      <h1>Zaklęcia</h1>
      <Komunikat blad={zaklecia.blad} />
      <Tabela wiersze={zaklecia.dane} kolumny={[
        ['Nazwa', 'nazwa'],
        ['Inkantacja', 'inkantacja'],
        ['Poziom', 'poziom_trudnosci'],
        ['Bazowe', 'bazowe'],
        ['Kategoria', 'kategoria'],
        ['Przedmiot', 'przedmiot'],
      ]} />

      {uzytkownik.rola === 'nauczyciel' && (
        <form className="karta" onSubmit={dodaj}>
          <h2>Nowe zaklęcie</h2>
          <label>Nazwa<input name="nazwa" required /></label>
          <label>Inkantacja<input name="inkantacja" /></label>
          <label>Poziom trudności<input name="poziom_trudnosci" type="number" min="1" max="10" /></label>
          <label>Zaklęcie bazowe
            <select name="nazwa_bazowego">
              <option value="">brak</option>
              {zaklecia.dane.map((z) => <option key={z.id}>{z.nazwa}</option>)}
            </select>
          </label>
          <label>Kategoria
            <select name="kategoria" required>
              {kategorie.dane.map((k) => <option key={k.id}>{k.kategoria}</option>)}
            </select>
          </label>
          <label>Przedmiot
            <select name="kod_przedmiotu" required>
              {mojePrzedmioty.map((p) => <option key={p.id} value={p.kod}>{p.nazwa}</option>)}
            </select>
          </label>
          <button>Dodaj</button>
          <Komunikat komunikat={komunikat} />
        </form>
      )}
    </>
  )
}
