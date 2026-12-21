import { useEffect, useState } from "react";
import { api, getUser } from "../api";

const pusty = { nazwa: "", inkantacja: "", poziom_trudnosci: 1, nazwa_bazowego: "", kategoria: "", kod_przedmiotu: "" };

function Spells() {
  const user = getUser();
  const [spells, setSpells] = useState([]);
  const [kategorie, setKategorie] = useState([]);
  const [moje, setMoje] = useState([]); // przedmioty zalogowanego nauczyciela
  const [form, setForm] = useState(pusty);
  const [komunikat, setKomunikat] = useState("");
  const [error, setError] = useState("");

  function load() {
    api("/zaklecia").then(setSpells).catch((e) => setError(e.message));
  }

  useEffect(() => {
    load();
    if (user?.rola === "nauczyciel") {
      api("/kategorie").then((k) => {
        setKategorie(k);
        setForm((f) => ({ ...f, kategoria: k[0] || "" }));
      });
      api("/przedmioty").then((p) => {
        const mine = p.filter((x) => x.id_nauczyciela === user.id);
        setMoje(mine);
        setForm((f) => ({ ...f, kod_przedmiotu: mine[0] ? mine[0].kod : "" }));
      });
    }
  }, []);

  function zmien(e) {
    setForm({ ...form, [e.target.name]: e.target.value });
  }

  function dodaj(e) {
    e.preventDefault();
    api("/zaklecia", { ...form, poziom_trudnosci: Number(form.poziom_trudnosci) })
      .then(() => {
        setKomunikat("Dodano zaklęcie.");
        setForm({ ...form, nazwa: "", inkantacja: "", nazwa_bazowego: "" });
        load();
      })
      .catch((err) => setKomunikat(err.message));
  }

  return (
    <div className="students-page">
      <h1>Zaklęcia</h1>
      <p>Księga zaklęć Szkoły Magii</p>

      {user?.rola === "nauczyciel" && (
        <form className="form-box" onSubmit={dodaj}>
          <h3>Dodaj zaklęcie</h3>
          <div className="form-grid">
            <input name="nazwa" placeholder="Nazwa" value={form.nazwa} onChange={zmien} required />
            <input name="inkantacja" placeholder="Inkantacja" value={form.inkantacja} onChange={zmien} />
            <select name="poziom_trudnosci" value={form.poziom_trudnosci} onChange={zmien}>
              {[1, 2, 3, 4, 5, 6, 7, 8, 9, 10].map((p) => (
                <option key={p} value={p}>Poziom {p}</option>
              ))}
            </select>
            <select name="kategoria" value={form.kategoria} onChange={zmien}>
              {kategorie.map((k) => (
                <option key={k} value={k}>{k}</option>
              ))}
            </select>
            <select name="kod_przedmiotu" value={form.kod_przedmiotu} onChange={zmien}>
              {moje.map((p) => (
                <option key={p.id} value={p.kod}>{p.nazwa}</option>
              ))}
            </select>
            <select name="nazwa_bazowego" value={form.nazwa_bazowego} onChange={zmien}>
              <option value="">Bez zaklęcia bazowego</option>
              {spells.map((s) => (
                <option key={s.id} value={s.nazwa}>Pochodne od: {s.nazwa}</option>
              ))}
            </select>
          </div>
          <button className="form-button" type="submit">Dodaj</button>
          {komunikat && <p className="form-msg">{komunikat}</p>}
        </form>
      )}

      {error && <p>{error}</p>}

      <div className="students-container">
        {spells.map((s) => (
          <div className="student-card" key={s.id}>
            <h2>{s.nazwa}</h2>
            <p>Inkantacja: {s.inkantacja || "—"}</p>
            <p>Poziom: {s.poziom_trudnosci}</p>
            <p>Kategoria: {s.kategoria}</p>
            <p>Przedmiot: {s.przedmiot}</p>
            {s.bazowe && <p>Pochodne od: {s.bazowe}</p>}
          </div>
        ))}
      </div>
    </div>
  );
}

export default Spells;
