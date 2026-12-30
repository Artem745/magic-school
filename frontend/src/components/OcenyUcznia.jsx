import { useState } from 'react'
import { api } from '../api.js'
import { useAkcja, useDane } from '../hooks.js'
import HistoriaOceny from './HistoriaOceny.jsx'
import Komunikat from './Komunikat.jsx'
import NowaOcena from './NowaOcena.jsx'
import Tabela from './Tabela.jsx'
import ZmianaOceny from './ZmianaOceny.jsx'

export default function OcenyUcznia({ idUcznia, rola }) {
  const oceny = useDane(`/oceny?id_ucznia=${idUcznia}`)
  const srednie = useDane(`/srednie?id_ucznia=${idUcznia}`)
  const zagrozenie = useDane(`/uczniowie/${idUcznia}/zagrozenie`)
  const { komunikat, wykonaj } = useAkcja()
  const [wybrana, setWybrana] = useState(null) // { ocena, tryb }

  // po kazdej zmianie pobieramy dane od nowa, srednie policzyla baza
  async function zapisz(sciezka, metoda, dane, tekst) {
    const udane = await wykonaj(() => api(sciezka, metoda, dane), tekst)
    if (udane) {
      setWybrana(null)
      oceny.odswiez()
      srednie.odswiez()
      zagrozenie.odswiez()
    }
    return udane
  }

  const przyciski = (ocena) => (
    <>
      {rola === 'nauczyciel' && (
        <>
          <button className="maly" onClick={() => setWybrana({ ocena, tryb: 'popraw' })}>popraw</button>
          <button className="maly" onClick={() => setWybrana({ ocena, tryb: 'anuluj' })}>anuluj</button>
        </>
      )}
      <button className="maly" onClick={() => setWybrana({ ocena, tryb: 'historia' })}>historia</button>
    </>
  )

  const kolumny = [
    ['Semestr', 'semestr'],
    ['Przedmiot', 'przedmiot'],
    ['Ocena', 'wartosc'],
    ['Waga', 'waga'],
    ['Opis', 'opis'],
    ['Data', (o) => o.data_wystawienia?.slice(0, 10)],
  ]
  if (rola !== 'uczen') kolumny.push(['', przyciski])

  return (
    <>
      {zagrozenie.dane.zagrozony && <p className="blad">Uwaga: uczeń zagrożony (średnia poniżej 3.0).</p>}
      <Komunikat komunikat={komunikat} blad={oceny.blad} />

      <h2>Średnie</h2>
      <Tabela wiersze={srednie.dane} kolumny={[
        ['Semestr', 'semestr'],
        ['Przedmiot', 'przedmiot'],
        ['Średnia', 'srednia'],
      ]} />

      <h2>Oceny cząstkowe</h2>
      <Tabela wiersze={oceny.dane} kolumny={kolumny} />

      {wybrana && wybrana.tryb !== 'historia' && (
        <ZmianaOceny key={wybrana.ocena.id + wybrana.tryb} {...wybrana} zapisz={zapisz} />
      )}
      {wybrana?.tryb === 'historia' && (
        <HistoriaOceny key={wybrana.ocena.id} idOceny={wybrana.ocena.id} />
      )}

      {rola === 'nauczyciel' && <NowaOcena idUcznia={idUcznia} zapisz={zapisz} />}
    </>
  )
}
