import { api } from '../api.js'
import { useAkcja, useDane, zFormularza } from '../hooks.js'
import Komunikat from './Komunikat.jsx'

export default function ResetHasla() {
  const uzytkownicy = useDane('/uzytkownicy')
  const { komunikat, wykonaj } = useAkcja()

  async function resetuj(e) {
    const { kto, nowe_haslo } = zFormularza(e)
    const formularz = e.target
    const [rola, id] = kto.split(':') // np. "uczen:5"
    const dane = { rola, id: Number(id), nowe_haslo }
    if (await wykonaj(() => api('/haslo/reset', 'POST', dane), 'Hasło ustawione')) formularz.reset()
  }

  return (
    <form className="karta" onSubmit={resetuj}>
      <h2>Reset hasła użytkownika</h2>
      <label>Użytkownik
        <select name="kto" required>
          {uzytkownicy.dane.map((u) => (
            <option key={u.rola + u.id} value={`${u.rola}:${u.id}`}>{u.nazwa} ({u.rola})</option>
          ))}
        </select>
      </label>
      <label>Nowe hasło<input name="nowe_haslo" type="password" required /></label>
      <button>Resetuj</button>
      <Komunikat komunikat={komunikat} />
    </form>
  )
}
