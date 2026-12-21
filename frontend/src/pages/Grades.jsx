import { useEffect, useState } from "react";
import { Link } from "react-router-dom";
import { api, getUser } from "../api";

const wartosci = [1, 1.5, 2, 2.5, 3, 3.5, 4, 4.5, 5, 5.5, 6]

function Grades() {
  const user = getUser();
  const jestNauczyciel = user?.rola === "nauczyciel";
  const [students, setStudents] = useState([]);
  // uczen od razu ma swoje id, nauczyciel wybiera ucznia z listy
  const [studentId, setStudentId] = useState(user?.rola === "uczen" ? user.id : null);
  const [data, setData] = useState(null);
  const [zapisy, setZapisy] = useState([]);
  const [zaklecia, setZaklecia] = useState([]);
  const [form, setForm] = useState({ id_zapisu: "", wartosc: 5, waga: 1, opis: "", id_zaklecia: "" });
  const [komunikat, setKomunikat] = useState("");
  const [error, setError] = useState("");

  function loadData() {
    if (!studentId) return;
    api(`/uczniowie/${studentId}/dzienniczek`)
      .then(setData)
      .catch((e) => setError(e.message));
  }

  // nauczyciel: pobierz liste uczniow i zaklecia
  useEffect(() => {
    if (jestNauczyciel) {
      api("/uczniowie")
        .then((list) => {
          setStudents(list);
          if (list.length > 0) setStudentId(list[0].id);
        })
        .catch((e) => setError(e.message));
      api("/zaklecia").then(setZaklecia).catch(() => {});
    }
  }, []);

  // przy zmianie ucznia: dzienniczek i (dla nauczyciela) jego zapisy na moje przedmioty
  useEffect(() => {
    setKomunikat("");
    loadData();
    if (jestNauczyciel && studentId) {
      api(`/uczniowie/${studentId}/zapisy`)
        .then((z) => {
          setZapisy(z);
          setForm((f) => ({ ...f, id_zapisu: z.length > 0 ? z[0].id : "", id_zaklecia: "" }));
        })
        .catch((e) => setError(e.message));
    }
  }, [studentId]);

  function zmien(e) {
    setForm({ ...form, [e.target.name]: e.target.value });
  }

  function wystaw(e) {
    e.preventDefault();
    api("/oceny", {
      id_zapisu: Number(form.id_zapisu),
      wartosc: Number(form.wartosc),
      waga: Number(form.waga),
      opis: form.opis || null,
      id_zaklecia: form.id_zaklecia ? Number(form.id_zaklecia) : null
    })
      .then(() => {
        setKomunikat("Wystawiono ocenę.");
        setForm({ ...form, opis: "", id_zaklecia: "" });
        loadData();
      })
      .catch((err) => setKomunikat(err.message));
  }

  if (!user) {
    return (
      <div className="grades-page">
        <h1>Dziennik ocen</h1>
        <p>Wybierz użytkownika w prawym górnym rogu.</p>
        <Link to="/" className="grades-back">← Powrót do strony głównej</Link>
      </div>
    );
  }

  // zaklecia do wyboru: tylko z przedmiotu wybranego zapisu
  const wybrany = zapisy.find((z) => String(z.id) === String(form.id_zapisu));
  const zakleciaPrzedmiotu = zaklecia.filter((z) => wybrany && z.id_przedmiotu === wybrany.id_przedmiotu);

  return (
    <div className="grades-page">
      <h1>Dziennik ocen</h1>

      {jestNauczyciel && (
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

      {jestNauczyciel && studentId && (
        <form className="form-box" onSubmit={wystaw}>
          <h3>Wystaw ocenę</h3>
          {zapisy.length === 0 ? (
            <p>Ten uczeń nie jest zapisany na Twoje przedmioty w otwartym semestrze.</p>
          ) : (
            <>
              <div className="form-grid">
                <select name="id_zapisu" value={form.id_zapisu} onChange={zmien}>
                  {zapisy.map((z) => (
                    <option key={z.id} value={z.id}>{z.przedmiot} ({z.semestr})</option>
                  ))}
                </select>
                <select name="wartosc" value={form.wartosc} onChange={zmien}>
                  {wartosci.map((w) => (
                    <option key={w} value={w}>Ocena {w}</option>
                  ))}
                </select>
                <select name="waga" value={form.waga} onChange={zmien}>
                  {[1, 2, 3, 4, 5].map((w) => (
                    <option key={w} value={w}>Waga {w}</option>
                  ))}
                </select>
                <select name="id_zaklecia" value={form.id_zaklecia} onChange={zmien}>
                  <option value="">Bez zaklęcia</option>
                  {zakleciaPrzedmiotu.map((z) => (
                    <option key={z.id} value={z.id}>{z.nazwa}</option>
                  ))}
                </select>
                <input name="opis" placeholder="Opis (np. Sprawdzian)" value={form.opis} onChange={zmien} />
              </div>
              <button className="form-button" type="submit">Wystaw</button>
            </>
          )}
          {komunikat && <p className="form-msg">{komunikat}</p>}
        </form>
      )}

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
