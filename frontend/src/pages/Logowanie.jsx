import { Link } from 'react-router-dom'
import { api } from '../api.js'
import Komunikat from '../components/Komunikat.jsx'
import { useAkcja, zFormularza } from '../hooks.js'

export default function Logowanie({ zaloguj }) {
  const { komunikat, wykonaj } = useAkcja()

  function wyslij(e) {
    const dane = zFormularza(e)
    wykonaj(async () => zaloguj(await api('/logowanie', 'POST', dane)), '')
  }

  return (
    <form className="logowanie" onSubmit={wyslij}>
      <h1>Szkoła Magii</h1>
      <label>E-mail<input name="email" type="email" required /></label>
      <label>Hasło<input name="haslo" type="password" required /></label>
      <button>Zaloguj</button>
      <Komunikat komunikat={komunikat} />
      <p><Link to="/">← Strona główna</Link></p>
    </form>
  )
}