import { api } from '../api.js'
import Komunikat from '../components/Komunikat.jsx'
import Tabela from '../components/Tabela.jsx'
import { useAkcja, useDane, zFormularza } from '../hooks.js'

export default function Import() {
  const bledy = useDane('/import-ocen/bledy')
  const { komunikat, wykonaj } = useAkcja()

  // kazda linia w polu tekstowym: id_zapisu;ocena;data
  function dodaj(e) {
    const { tekst } = zFormularza(e)
    const wiersze = (tekst || '').split('\n').filter((l) => l.trim()).map((linia) => {
      const [idZapisu, wartosc, data] = linia.split(';').map((x) => x.trim())
      return { id_zapisu: idZapisu || null, wartosc: wartosc || null, data_wystawienia: data || null }
    })
    wykonaj(() => api('/import-ocen/wiersze', 'POST', wiersze), `Dodano wierszy: ${wiersze.length}`)
  }

  async function uruchom() {
    await wykonaj(() => api('/import-ocen', 'POST'), 'Import wykonany')
    bledy.odswiez()
  }

  return (
    <>
      <h1>Import ocen</h1>
      <form className="karta" onSubmit={dodaj}>
        <label>Wiersze (id_zapisu;ocena;data), po jednym w linii
          <textarea name="tekst" rows="5" placeholder="12;4.5;2026-12-01" required />
        </label>
        <button>1. Wczytaj wiersze</button>
      </form>
      <button onClick={uruchom}>2. Uruchom import</button>
      <Komunikat komunikat={komunikat} />

      <h2>Odrzucone wiersze</h2>
      <Komunikat blad={bledy.blad} />
      <Tabela wiersze={bledy.dane} kolumny={[
        ['ID zapisu', 'id_zapisu'],
        ['Ocena', 'wartosc'],
        ['Błąd', 'blad'],
      ]} />
    </>
  )
}
