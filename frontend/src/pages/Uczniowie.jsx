import { useState } from 'react'
import { Link } from 'react-router-dom'
import { api } from '../api.js'
import Komunikat from '../components/Komunikat.jsx'
import Tabela from '../components/Tabela.jsx'
import { useAkcja, useDane, zFormularza } from '../hooks.js'

export default function Uczniowie({ uzytkownik }) {
  const [dom, setDom] = useState('')
  const domy = useDane('/domy')
  const uczniowie = useDane(dom ? `/uczniowie?dom=${dom}` : '/uczniowie')
  const { komunikat, wykonaj } = useAkcja()

  async function dodaj(e) {
    const dane = zFormularza(e)
    const formularz = e.target
    const udane = await wykonaj(() => api('/uczniowie', 'POST', dane), 'Dodano ucznia')
    if (udane) {
      formularz.reset()
      uczniowie.odswiez()
    }
  }

  return (
    <>
      <h1>Uczniowie</h1>

      <label>Dom
        <select value={dom} onChange={(e) => setDom(e.target.value)}>
          <option value="">wszystkie</option>
          {domy.dane.map((d) => <option key={d.id}>{d.nazwa}</option>)}
        </select>
      </label>

      <Komunikat blad={uczniowie.blad} />
      <Tabela wiersze={uczniowie.dane} kolumny={[
        ['Imię', 'imie'],
        ['Nazwisko', 'nazwisko'],
        ['Rok', 'rok_nauki'],
        ['Dom', 'dom'],
        ['Średnia', 'srednia_ogolna'],
        ['', (u) => <Link to={`/oceny?uczen=${u.id}`}>oceny</Link>],
      ]} />

      {uzytkownik.rola === 'administrator' && (
        <form className="karta" onSubmit={dodaj}>
          <h2>Nowy uczeń</h2>
          <label>Imię<input name="imie" required /></label>
          <label>Nazwisko<input name="nazwisko" required /></label>
          <label>Data urodzenia<input name="data_urodzenia" type="date" /></label>
          <label>Rok nauki<input name="rok_nauki" type="number" min="1" max="7" required /></label>
          <label>Dom
            <select name="nazwa_domu" required>
              {domy.dane.map((d) => <option key={d.id}>{d.nazwa}</option>)}
            </select>
          </label>
          <label>E-mail<input name="email" type="email" /></label>
          <label>Hasło (min. 8 znaków)<input name="haslo" type="password" /></label>
          <button>Dodaj</button>
          <Komunikat komunikat={komunikat} />
        </form>
      )}
    </>
  )
}
