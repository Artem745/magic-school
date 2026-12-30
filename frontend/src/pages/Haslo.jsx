import { api } from '../api.js'
import Komunikat from '../components/Komunikat.jsx'
import ResetHasla from '../components/ResetHasla.jsx'
import { useAkcja, zFormularza } from '../hooks.js'

export default function Haslo({ uzytkownik }) {
  const { komunikat, wykonaj } = useAkcja()

  async function zmien(e) {
    const dane = zFormularza(e)
    const formularz = e.target
    if (await wykonaj(() => api('/haslo/zmiana', 'POST', dane), 'Hasło zmienione')) formularz.reset()
  }

  return (
    <>
      <h1>Hasło</h1>
      <form className="karta" onSubmit={zmien}>
        <h2>Zmiana hasła</h2>
        <label>Obecne hasło<input name="stare_haslo" type="password" required /></label>
        <label>Nowe hasło<input name="nowe_haslo" type="password" required /></label>
        <button>Zmień</button>
        <Komunikat komunikat={komunikat} />
      </form>
      {uzytkownik.rola === 'administrator' && <ResetHasla />}
    </>
  )
}
