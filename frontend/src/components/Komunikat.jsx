export default function Komunikat({ komunikat, blad }) {
  if (blad) return <p className="blad">{blad}</p>
  if (!komunikat) return null
  return <p className={komunikat.typ}>{komunikat.tekst}</p>
}
