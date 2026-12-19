import { useEffect, useState } from "react";
import { Link } from "react-router-dom";
import { api, getUser } from "../api";

function Grades() {
  const user = getUser();
  const [students, setStudents] = useState([]);
  // uczen od razu ma swoje id, nauczyciel wybiera ucznia z listy
  const [studentId, setStudentId] = useState(user?.rola === "uczen" ? user.id : null);
  const [data, setData] = useState(null);
  const [error, setError] = useState("");

  // nauczyciel: pobierz liste uczniow i wybierz pierwszego
  useEffect(() => {
    if (user?.rola === "nauczyciel") {
      api("/uczniowie")
        .then((list) => {
          setStudents(list);
          if (list.length > 0) setStudentId(list[0].id);
        })
        .catch((e) => setError(e.message));
    }
  }, []);

  // pobierz dzienniczek za kazdym razem, gdy zmieni sie wybrany uczen
  useEffect(() => {
    if (!studentId) return;
    api(`/uczniowie/${studentId}/dzienniczek`)
      .then(setData)
      .catch((e) => setError(e.message));
  }, [studentId]);

  if (!user) {
    return (
      <div className="grades-page">
        <h1>Dziennik ocen</h1>
        <p>Wybierz użytkownika w prawym górnym rogu.</p>
        <Link to="/" className="grades-back">← Powrót do strony głównej</Link>
      </div>
    );
  }

  return (
    <div className="grades-page">
      <h1>Dziennik ocen</h1>

      {user.rola === "nauczyciel" && (
        <div className="grades-select">
          <label>Wybierz ucznia:</label>
          <select value={studentId || ""} onChange={(e) => setStudentId(Number(e.target.value))}>
            {students.map((s) => (
              <option key={s.id} value={s.id}>{s.imie} {s.nazwisko}</option>
            ))}
          </select>
        </div>
      )}

      {error && <p>{error}</p>}

      {data && (
        <div className="grades-content">
          <h2>{data.uczen.imie} {data.uczen.nazwisko}</h2>
          <p>Dom: {data.uczen.dom}</p>

          <table className="grades-table">
            <thead>
              <tr><th>Przedmiot</th><th>Ocena</th><th>Waga</th><th>Data</th></tr>
            </thead>
            <tbody>
              {data.oceny.map((o) => (
                <tr key={o.id}>
                  <td>{o.przedmiot}</td>
                  <td><span className={`grade grade-${Math.round(o.wartosc)}`}>{o.wartosc}</span></td>
                  <td>{o.waga}</td>
                  <td>{new Date(o.data_wystawienia).toLocaleDateString("pl-PL")}</td>
                </tr>
              ))}
            </tbody>
          </table>

          <div className="average">
            {data.srednie.map((s) => (
              <p key={s.przedmiot + s.semestr}>
                {s.przedmiot} ({s.semestr}): {s.srednia != null ? Number(s.srednia).toFixed(2) : "—"}
              </p>
            ))}
            Średnia ogólna:{" "}
            <span>
              {data.uczen.srednia_ogolna != null ? Number(data.uczen.srednia_ogolna).toFixed(2) : "—"}
            </span>
          </div>
        </div>
      )}

      <Link to="/" className="grades-back">← Powrót do strony głównej</Link>
    </div>
  );
}

export default Grades;