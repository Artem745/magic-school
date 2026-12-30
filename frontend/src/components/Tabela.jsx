// kolumny: [naglowek, pole albo funkcja(wiersz)]
export default function Tabela({ kolumny, wiersze }) {
  if (!wiersze.length) return <p className="szary">Brak danych.</p>

  return (
    <div className="przewijanie">
      <table>
        <thead>
          <tr>{kolumny.map(([naglowek]) => <th key={naglowek}>{naglowek}</th>)}</tr>
        </thead>
        <tbody>
          {wiersze.map((wiersz, nr) => (
            <tr key={wiersz.id ?? nr}>
              {kolumny.map(([naglowek, pole]) => (
                <td key={naglowek}>{typeof pole === 'function' ? pole(wiersz) : wiersz[pole]}</td>
              ))}
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  )
}
