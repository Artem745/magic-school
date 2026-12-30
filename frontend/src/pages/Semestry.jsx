import { useState } from 'react'
import { api } from '../api.js'
import Komunikat from '../components/Komunikat.jsx'
import Tabela from '../components/Tabela.jsx'
import { useAkcja, useDane } from '../hooks.js'

export default function Semestry({ uzytkownik }) {
  const semestry = useDane('/semestry')
  const { komunikat, wykonaj } = useAkcja()
  const [linie, setLinie] = useState([])

  async function zamknij(semestr) {
    if (!window.confirm(`Zamknąć semestr ${semestr.nazwa}? Tego nie da się cofnąć.`)) return
    await wykonaj(async () => {
      const wynik = await api(`/semestry/${semestr.id}/zamknij`, 'POST')
      setLinie(wynik.linie)
    }, 'Semestr zamknięty')
    semestry.odswiez()
  }

  const kolumny = [
    ['Nazwa', 'nazwa'],
    ['Od', (s) => s.data_od.slice(0, 10)],
    ['Do', (s) => s.data_do.slice(0, 10)],
    ['Status', 'status'],
  ]
  if (uzytkownik.rola === 'administrator') {
    kolumny.push(['', (s) => s.status === 'OTWARTY' && (
      <button className="maly" onClick={() => zamknij(s)}>zamknij</button>
    )])
  }

  return (
    <>
      <h1>Semestry</h1>
      <Komunikat komunikat={komunikat} blad={semestry.blad} />
      <Tabela wiersze={semestry.dane} kolumny={kolumny} />
      {linie.length > 0 && <pre>{linie.join('\n')}</pre>}
    </>
  )
}
