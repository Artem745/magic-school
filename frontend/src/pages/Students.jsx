import { useEffect, useState } from "react";
import { api, getUser } from "../api";
import { houseLogos } from "../houses";

// lista domow do filtra: Gryffindor, Slytherin, Ravenclaw, Hufflepuff
const houses = Object.keys(houseLogos);

const pusty = { imie: "", nazwisko: "", data_urodzenia: "", rok_nauki: 1, dom: houses[0], email: "" };

function Students() {
  const user = getUser();
  const [students, setStudents] = useState([]);
  const [error, setError] = useState("");
  const [search, setSearch] = useState("");
  const [selectedHouse, setSelectedHouse] = useState("Wszystkie");
  const [form, setForm] = useState(pusty);
  const [komunikat, setKomunikat] = useState("");

  function load() {
    api("/uczniowie").then(setStudents).catch((e) => setError(e.message));
  }

  useEffect(() => {
    if (!user) {
      setError("Wybierz użytkownika w prawym górnym rogu.");
      return;
    }
    load();
  }, []);

  function zmien(e) {
    setForm({ ...form, [e.target.name]: e.target.value });
  }

  function dodaj(e) {
    e.preventDefault();
    api("/uczniowie", {
      ...form,
      rok_nauki: Number(form.rok_nauki),
      data_urodzenia: form.data_urodzenia || null
    })
      .then(() => {
        setKomunikat("Dodano ucznia.");
        setForm(pusty);
        load();
      })
      .catch((err) => setKomunikat(err.message));
  }

  const filtered = students.filter(
    (s) =>
      `${s.imie} ${s.nazwisko}`.toLowerCase().includes(search.toLowerCase()) &&
      (selectedHouse === "Wszystkie" || s.dom === selectedHouse)
  );

  return (
    <div className="students-page">
      <h1>Uczniowie Hogwartu</h1>
      <p>Lista uczniów naszej magicznej szkoły</p>

      {user?.rola === "nauczyciel" && (
        <form className="form-box" onSubmit={dodaj}>
          <h3>Dodaj ucznia</h3>
          <div className="form-grid">
            <input name="imie" placeholder="Imię" value={form.imie} onChange={zmien} required />
            <input name="nazwisko" placeholder="Nazwisko" value={form.nazwisko} onChange={zmien} required />
            <input name="email" type="email" placeholder="E-mail" value={form.email} onChange={zmien} required />
            <input name="data_urodzenia" type="date" value={form.data_urodzenia} onChange={zmien} />
            <select name="rok_nauki" value={form.rok_nauki} onChange={zmien}>
              {[1, 2, 3, 4, 5, 6, 7].map((r) => (
                <option key={r} value={r}>{r} rok</option>
              ))}
            </select>
            <select name="dom" value={form.dom} onChange={zmien}>
              {houses.map((h) => (
                <option key={h} value={h}>{h}</option>
              ))}
            </select>
          </div>
          <button className="form-button" type="submit">Dodaj</button>
          {komunikat && <p className="form-msg">{komunikat}</p>}
        </form>
      )}

      <input
        type="text"
        placeholder="Szukaj ucznia..."
        value={search}
        onChange={(e) => setSearch(e.target.value)}
        className="search-input"
      />

      <select
        className="house-filter"
        value={selectedHouse}
        onChange={(e) => setSelectedHouse(e.target.value)}
      >
        <option value="Wszystkie">Wszystkie domy</option>
        {houses.map((h) => (
          <option key={h} value={h}>{h}</option>
        ))}
      </select>

      {error && <p>{error}</p>}

      <div className="students-container">
        {filtered.map((s) => (
          <div className="student-card" key={s.id}>
            <img src={houseLogos[s.dom]} alt={s.dom} className="student-logo" />
            <h2>{s.imie} {s.nazwisko}</h2>
            <p>Dom: {s.dom}</p>
            <p>Rok nauki: {s.rok_nauki} rok</p>
          </div>
        ))}
      </div>
    </div>
  );
}

export default Students;
