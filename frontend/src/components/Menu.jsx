import { Link, NavLink } from 'react-router-dom'
import { pozycje } from '../pozycje.js'

export default function Menu({ rola, wyloguj }) {
  return (
    <nav className="menu">
      <Link className="logo" to="/">✦ Szkoła Magii</Link>
      {pozycje
        .filter((p) => p.role.includes(rola))
        .map((p) => <NavLink key={p.adres} to={p.adres} end>{p.nazwa}</NavLink>)}
      <button className="wyloguj" onClick={wyloguj}>Wyloguj</button>
    </nav>
  )
}