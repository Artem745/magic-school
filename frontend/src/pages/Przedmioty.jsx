import Komunikat from '../components/Komunikat.jsx'
import Tabela from '../components/Tabela.jsx'
import { useDane } from '../hooks.js'

export default function Przedmioty() {
  const { dane, blad } = useDane('/przedmioty')

  return (
    <>
      <h1>Przedmioty</h1>
      <Komunikat blad={blad} />
      <Tabela wiersze={dane} kolumny={[
        ['Kod', 'kod'],
        ['Nazwa', 'nazwa'],
        ['Rok', 'rok_nauki'],
        ['Nauczyciel', 'nauczyciel'],
        ['Opis', 'opis'],
      ]} />
    </>
  )
}
