import { zFormularza } from '../hooks.js'

// poprawa albo anulowanie, w obu przypadkach trzeba podac powod
export default function ZmianaOceny({ ocena, tryb, zapisz }) {
  function wyslij(e) {
    const dane = zFormularza(e)
    if (tryb === 'popraw') zapisz(`/oceny/${ocena.id}`, 'PUT', dane, 'Poprawiono ocenę')
    else zapisz(`/oceny/${ocena.id}/anuluj`, 'POST', dane, 'Anulowano ocenę')
  }

  return (
    <form className="karta" onSubmit={wyslij}>
      <h2>{tryb === 'popraw' ? 'Poprawa oceny' : 'Anulowanie oceny'} {ocena.wartosc} ({ocena.przedmiot})</h2>
      {tryb === 'popraw' && (
        <label>Nowa ocena
          <input name="nowa_wartosc" type="number" min="1" max="6" step="0.5" defaultValue={ocena.wartosc} required />
        </label>
      )}
      <label>Powód<input name="powod" required /></label>
      <button>Zapisz</button>
    </form>
  )
}
