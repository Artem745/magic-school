import { Link } from 'react-router-dom'
import './StronaGlowna.css'

import gryffindorPhoto from '../assets/gryffindor.webp'
import slytherinPhoto from '../assets/slytherin.webp'
import ravenclawPhoto from '../assets/ravenclaw.webp'
import hufflepuffPhoto from '../assets/hufflepuff.webp'
import ravenclawLogo from '../assets/ravenclaw-logo.webp'
import gryffindorLogo from '../assets/gryffindor-logo.webp'
import slytherinLogo from '../assets/slytherin-logo.webp'
import hufflepuffLogo from '../assets/hufflepuff-logo.webp'

const KAFELKI = [
  { ikona: '📖', nazwa: 'Dzienniczek', adres: '/start' },
  { ikona: '🏰', nazwa: 'Domy', adres: '#domy' },
  { ikona: '✉️', nazwa: 'Kontakt', adres: '#kontakt' },
]

const DOMY = [
  {
    nazwa: 'Gryffindor',
    zdjecie: gryffindorPhoto,
    herb: gryffindorLogo,
    opis: 'Odwaga, męstwo, honor i determinacja.',
    zwierze: 'Lew',
    cechy: 'Odwaga • lojalność • śmiałość',
    motto: 'Tam, gdzie inni się cofają, Gryffindor rusza naprzód.',
  },
  {
    nazwa: 'Slytherin',
    zdjecie: slytherinPhoto,
    herb: slytherinLogo,
    opis: 'Ambicja, spryt, zaradność i determinacja.',
    zwierze: 'Wąż',
    cechy: 'Ambicja • zaradność • przebiegłość',
    motto: 'Wielkie cele wymagają odwagi, planu i wytrwałości.',
  },
  {
    nazwa: 'Ravenclaw',
    zdjecie: ravenclawPhoto,
    herb: ravenclawLogo,
    opis: 'Mądrość, wiedza, inteligencja i kreatywność.',
    zwierze: 'Orzeł',
    cechy: 'Mądrość • ciekawość • kreatywność',
    motto: 'Umysł jest największym skarbem czarodzieja.',
  },
  {
    nazwa: 'Hufflepuff',
    zdjecie: hufflepuffPhoto,
    herb: hufflepuffLogo,
    opis: 'Lojalność, cierpliwość, uczciwość i pracowitość.',
    zwierze: 'Borsuk',
    cechy: 'Uczciwość • cierpliwość • życzliwość',
    motto: 'Każdy zasługuje na szacunek i miejsce w naszej społeczności.',
  },
]

export default function StronaGlowna({ uzytkownik }) {
  return (
    <div className="glowna">
      <header className="gora">
        <span className="marka">
          <span className="marka-symbol">✦</span> Szkoła Magii
        </span>

        <Link className="przycisk" to="/start">
          {uzytkownik ? 'Mój dzienniczek' : 'Zaloguj się'}
        </Link>
      </header>

      <section className="baner">
        <div className="baner-tresc">
          <span className="nadtytul">Witamy w magicznym świecie</span>
          <h1>Witamy w Szkole Magii</h1>
          <p>Siedem lat nauki zaklęć, eliksirów i transmutacji.</p>

          <Link className="przycisk jasny" to="/start">
            Otwórz dzienniczek <span aria-hidden="true">→</span>
          </Link>
        </div>

        <span className="baner-ozdoba" aria-hidden="true">✧</span>
      </section>

      <nav className="kafelki" aria-label="Nawigacja główna">
        {KAFELKI.map((k) => {
          const zawartosc = (
            <>
              <span>{k.ikona}</span>
              {k.nazwa}
            </>
          )

          return k.adres.startsWith('#')
            ? <a key={k.nazwa} href={k.adres}>{zawartosc}</a>
            : <Link key={k.nazwa} to={k.adres}>{zawartosc}</Link>
        })}
      </nav>

      <section className="sekcja domy-sekcja" id="domy">
        <div className="sekcja-naglowek">
          <span className="nadtytul">Poznaj swoją magiczną społeczność</span>
          <h2>Nasze domy</h2>
          <p>
            Każdy dom ma własną historię, wartości i wyjątkowych uczniów.
            Odkryj, co czyni je niezwykłymi.
          </p>
        </div>

        <div className="siatka">
          {DOMY.map((dom) => (
            <article className="karta-domu" key={dom.nazwa}>
              <div className="dom-zdjecie-wrap">
                <img
                  className="dom-zdjecie"
                  src={dom.zdjecie}
                  alt={`Uczniowie domu ${dom.nazwa}`}
                />
              </div>

              <div className="dom-tresc">
                {dom.herb && (
                  <img
                    className="dom-herb"
                    src={dom.herb}
                    alt={`Herb domu ${dom.nazwa}`}
                  />
                )}

                <h3>{dom.nazwa}</h3>
                <p className="dom-opis">{dom.opis}</p>

                <div className="dom-cechy">
                  <span><strong>Symbol:</strong> {dom.zwierze}</span>
                  <span><strong>Cechy:</strong> {dom.cechy}</span>
                </div>

                <p className="dom-motto">„{dom.motto}”</p>
              </div>
            </article>
          ))}
        </div>
      </section>

      <footer id="kontakt">
        <div>
          <strong>✦ Szkoła Magii</strong>
          <span>sekretariat@szkola-magii.test</span>
        </div>
      </footer>
    </div>
  )
}