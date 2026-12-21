import { useEffect, useState } from "react";
import { api, getUser } from "../api";
import { houseLogos } from "../houses";

const houses = Object.keys(houseLogos);

function HouseReport() {
  const [dom, setDom] = useState(houses[0]);
  const [rows, setRows] = useState([]);
  const [error, setError] = useState("");

  useEffect(() => {
    if (!getUser()) {
      setError("Wybierz użytkownika w prawym górnym rogu.");
      return;
    }
    api(`/domy/${encodeURIComponent(dom)}/raport`)
      .then((r) => {
        setRows(r);
        setError("");
      })
      .catch((e) => setError(e.message));
  }, [dom]);

  return (
    <div className="grades-page">
      <h1>Raport domu</h1>
      <p>Ranking uczniów według średniej ogólnej</p>

      <div className="grades-select">
        <label>Wybierz dom:</label>
        <select value={dom} onChange={(e) => setDom(e.target.value)}>
          {houses.map((h) => (
            <option key={h} value={h}>{h}</option>
          ))}
        </select>
      </div>

      {error && <p>{error}</p>}

      {rows.length > 0 && (
        <div className="grades-content">
          <h2>{dom}</h2>
          <table className="grades-table">
            <thead>
              <tr><th>Miejsce</th><th>Uczeń</th><th>Rok</th><th>Średnia</th></tr>
            </thead>
            <tbody>
              {rows.map((r, i) => (
                <tr key={i}>
                  <td>{r.miejsce}</td>
                  <td>{r.imie} {r.nazwisko}</td>
                  <td>{r.rok_nauki}</td>
                  <td>{r.srednia_ogolna != null ? Number(r.srednia_ogolna).toFixed(2) : "—"}</td>
                </tr>
              ))}
            </tbody>
          </table>
          <div className="average">
            Średnia domu:{" "}
            <span>{rows[0].srednia_domu != null ? Number(rows[0].srednia_domu).toFixed(2) : "—"}</span>
          </div>
        </div>
      )}
    </div>
  );
}

export default HouseReport;
