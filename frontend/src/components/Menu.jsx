import { NavLink } from 'react-router-dom'
import { pozycje } from '../pozycje.js'

export default function Menu({ rola, wyloguj }) {
  return (
    <nav className="menu">
      <div className="logo">✦ Szkoła Magii</div>
      {pozycje
        .filter((p) => p.role.includes(rola))
        .map((p) => <NavLink key={p.adres} to={p.adres} end>{p.nazwa}</NavLink>)}
      <button className="wyloguj" onClick={wyloguj}>Wyloguj</button>
    </nav>
  )
}
