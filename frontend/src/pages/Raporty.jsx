import { useState } from 'react'
import Tabela from '../components/Tabela.jsx'
import { useDane } from '../hooks.js'

export default function Raporty() {
  const [dom, setDom] = useState('')
  const domy = useDane('/domy')
  const ranking = useDane(dom ? `/raporty/domy/${dom}` : null)

  const sredniaDomu = ranking.dane?.[0]?.srednia_domu

  return (
    <>
      <h1>Raporty</h1>

      <h2>Ranking domu</h2>

      <label>Dom
        <select value={dom} onChange={(e) => setDom(e.target.value)}>
          <option value="" disabled>wybierz dom</option>
          {domy.dane.map((d) => (
            <option key={d.id}>{d.nazwa}</option>
          ))}
        </select>
      </label>

      {dom && ranking.dane?.length > 0 && (
        <>
          <p><strong>Średnia domu: {sredniaDomu}</strong></p>

          <Tabela wiersze={ranking.dane} kolumny={[
            ['Miejsce', 'miejsce'],
            ['Imię', 'imie'],
            ['Nazwisko', 'nazwisko'],
            ['Rok', 'rok_nauki'],
            ['Średnia', 'srednia_ogolna'],
          ]} />
        </>
      )}
    </>
  )
}