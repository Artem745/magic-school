import Komunikat from '../components/Komunikat.jsx'
import Tabela from '../components/Tabela.jsx'
import { useDane } from '../hooks.js'

export default function Nauczyciele() {
  const { dane, blad } = useDane('/nauczyciele')

  return (
    <>
      <h1>Nauczyciele</h1>
      <Komunikat blad={blad} />
      <Tabela wiersze={dane} kolumny={[
        ['Tytuł', 'tytul'],
        ['Imię', 'imie'],
        ['Nazwisko', 'nazwisko'],
        ['Opiekun domu', 'opiekun_domu'],
        ['Przedmioty', 'przedmioty'],
      ]} />
    </>
  )
}
