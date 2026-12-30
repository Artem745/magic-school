import { useDane } from '../hooks.js'
import Komunikat from './Komunikat.jsx'
import Tabela from './Tabela.jsx'

export default function HistoriaOceny({ idOceny }) {
  const { dane, blad } = useDane(`/oceny/${idOceny}/historia`)

  return (
    <>
      <h2>Historia zmian</h2>
      <Komunikat blad={blad} />
      <Tabela wiersze={dane} kolumny={[
        ['Operacja', 'operacja'],
        ['Stara', 'stara_wartosc'],
        ['Nowa', 'nowa_wartosc'],
        ['Powód', 'powod'],
        ['Data', (w) => w.data_zmiany?.slice(0, 16).replace('T', ' ')],
      ]} />
    </>
  )
}
