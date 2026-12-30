import { useSearchParams } from 'react-router-dom'
import OcenyUcznia from '../components/OcenyUcznia.jsx'
import { useDane } from '../hooks.js'

export default function Oceny({ uzytkownik }) {
  // wybrany uczen jest w adresie: /oceny?uczen=5
  const [parametry, setParametry] = useSearchParams()
  const jestUczniem = uzytkownik.rola === 'uczen'
  const uczniowie = useDane(jestUczniem ? null : '/uczniowie')
  const idUcznia = jestUczniem ? uzytkownik.id : parametry.get('uczen')

  return (
    <>
      <h1>Oceny</h1>
      {!jestUczniem && (
        <label>Uczeń
          <select value={idUcznia || ''} onChange={(e) => setParametry({ uczen: e.target.value })}>
            <option value="" disabled>wybierz ucznia</option>
            {uczniowie.dane.map((u) => (
              <option key={u.id} value={u.id}>{u.nazwisko} {u.imie} (rok {u.rok_nauki})</option>
            ))}
          </select>
        </label>
      )}
      {/* key: po zmianie ucznia komponent startuje od nowa */}
      {idUcznia && <OcenyUcznia key={idUcznia} idUcznia={idUcznia} rola={uzytkownik.rola} />}
    </>
  )
}
