import { useState } from 'react'
import { Navigate, Route, Routes, useNavigate } from 'react-router-dom'
import Menu from './components/Menu.jsx'
import Haslo from './pages/Haslo.jsx'
import Import from './pages/Import.jsx'
import Logowanie from './pages/Logowanie.jsx'
import Nauczyciele from './pages/Nauczyciele.jsx'
import Oceny from './pages/Oceny.jsx'
import Przedmioty from './pages/Przedmioty.jsx'
import Raporty from './pages/Raporty.jsx'
import Semestry from './pages/Semestry.jsx'
import Start from './pages/Start.jsx'
import Uczniowie from './pages/Uczniowie.jsx'
import Zagrozeni from './pages/Zagrozeni.jsx'
import Zaklecia from './pages/Zaklecia.jsx'
import { pozycje } from './pozycje.js'

export default function App() {
  const [uzytkownik, setUzytkownik] = useState(() => JSON.parse(localStorage.getItem('uzytkownik')))
  const navigate = useNavigate()

  function zaloguj(dane) {
    localStorage.setItem('uzytkownik', JSON.stringify(dane))
    setUzytkownik(dane)
    navigate('/')
  }

  function wyloguj() {
    localStorage.removeItem('uzytkownik')
    setUzytkownik(null)
  }

  if (!uzytkownik) return <Logowanie zaloguj={zaloguj} />

  const strony = {
    '/': <Start uzytkownik={uzytkownik} />,
    '/uczniowie': <Uczniowie uzytkownik={uzytkownik} />,
    '/nauczyciele': <Nauczyciele />,
    '/przedmioty': <Przedmioty />,
    '/oceny': <Oceny uzytkownik={uzytkownik} />,
    '/zagrozeni': <Zagrozeni />,
    '/zaklecia': <Zaklecia uzytkownik={uzytkownik} />,
    '/raporty': <Raporty />,
    '/semestry': <Semestry uzytkownik={uzytkownik} />,
    '/import': <Import />,
    '/haslo': <Haslo uzytkownik={uzytkownik} />,
  }

  return (
    <div className="uklad">
      <Menu rola={uzytkownik.rola} wyloguj={wyloguj} />
      <div className="prawa">
        <header>
          <strong>{uzytkownik.nazwa}</strong>
          <span className="szary">{uzytkownik.rola}</span>
        </header>
        <main>
          <Routes>
            {/* tylko strony dostepne dla roli; backend i tak sprawdza uprawnienia */}
            {pozycje.filter((p) => p.role.includes(uzytkownik.rola)).map((p) => (
              <Route key={p.adres} path={p.adres} element={strony[p.adres]} />
            ))}
            <Route path="*" element={<Navigate to="/" />} />
          </Routes>
        </main>
      </div>
    </div>
  )
}
