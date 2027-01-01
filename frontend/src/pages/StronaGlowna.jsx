import { Link } from 'react-router-dom'
import './StronaGlowna.css'

const KAFELKI = [
  { ikona: '📖', nazwa: 'Dzienniczek', adres: '/start' },
  { ikona: '🏰', nazwa: 'Domy', adres: '#domy' },
  { ikona: '🪄', nazwa: 'Nauka', adres: '#nauka' },
  { ikona: '✉️', nazwa: 'Kontakt', adres: '#kontakt' },
]

const DOMY = ['Gryffindor', 'Slytherin', 'Ravenclaw', 'Hufflepuff']

export default function StronaGlowna({ uzytkownik }) {
  return (
    <div className="glowna">
      <header className="gora">
        <span className="marka">✦ Szkoła Magii</span>
        <Link className="przycisk" to="/start">
          {uzytkownik ? 'Mój dzienniczek' : 'Zaloguj się'}
        </Link>
      </header>

      <section className="baner">
        <h1>Witamy w Szkole Magii</h1>
        <p>Siedem lat nauki zaklęć, eliksirów i transmutacji.</p>
        <Link className="przycisk jasny" to="/start">Otwórz dzienniczek</Link>
      </section>

      <nav className="kafelki">
        {KAFELKI.map((k) => {
          const zawartosc = <><span>{k.ikona}</span>{k.nazwa}</>
          // "#..." to miejsce na tej samej stronie, reszta to trasy aplikacji
          return k.adres.startsWith('#')
            ? <a key={k.nazwa} href={k.adres}>{zawartosc}</a>
            : <Link key={k.nazwa} to={k.adres}>{zawartosc}</Link>
        })}
      </nav>

      <section className="sekcja" id="domy">
        <h2>Nasze domy</h2>
        <div className="siatka">
          {DOMY.map((dom) => <div className="pole" key={dom}>{dom}</div>)}
        </div>
      </section>

      <section className="sekcja" id="nauka">
        <h2>Nauka</h2>
        <p>
          Uczniowie poznają między innymi zaklęcia, eliksiry, zielarstwo i obronę przed czarną magią.
          Oceny, średnie i ostrzeżenia o zagrożeniu są dostępne w dzienniczku.
        </p>
      </section>

      <footer id="kontakt">
        <strong>Szkoła Magii</strong>
        <span>sekretariat@szkola-magii.test</span>
        <span>Projekt studencki - Bazy danych 2</span>
      </footer>
    </div>
  )
}
