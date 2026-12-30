import { Link } from 'react-router-dom'
import Komunikat from '../components/Komunikat.jsx'
import Tabela from '../components/Tabela.jsx'
import { useDane } from '../hooks.js'

export default function Zagrozeni() {
  const { dane, blad } = useDane('/uczniowie/zagrozeni')

  return (
    <>
      <h1>Uczniowie zagrożeni</h1>
      <Komunikat blad={blad} />
      <Tabela wiersze={dane} kolumny={[
        ['Imię', 'imie'],
        ['Nazwisko', 'nazwisko'],
        ['Rok', 'rok_nauki'],
        ['Dom', 'dom'],
        ['Średnia', 'srednia_ogolna'],
        ['', (u) => <Link to={`/oceny?uczen=${u.id}`}>oceny</Link>],
      ]} />
    </>
  )
}
