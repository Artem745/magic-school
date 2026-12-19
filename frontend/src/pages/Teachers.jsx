import { useEffect, useState } from "react";
import { api } from "../api";
import { houseLogos } from "../houses";

function Teachers() {
  const [teachers, setTeachers] = useState([]);
  const [error, setError] = useState("");
  const [search, setSearch] = useState("");

  useEffect(() => {
    api("/nauczyciele").then(setTeachers).catch((e) => setError(e.message));
  }, []);

  const filtered = teachers.filter((t) =>
    `${t.imie} ${t.nazwisko}`.toLowerCase().includes(search.toLowerCase())
  );

  return (
    <div className="students-page">

      <h1>Nauczyciele Hogwartu</h1>

      <p>Poznaj naszych nauczycieli i ich przedmioty</p>

      <input
        type="text"
        placeholder="Szukaj nauczyciela..."
        value={search}
        onChange={(e) => setSearch(e.target.value)}
        className="search-input"
      />

      {error && <p>{error}</p>}

      <div className="students-container">

        {filtered.map((t) => (
          <div className="student-card" key={t.id}>

            {t.opiekun_domu && houseLogos[t.opiekun_domu] && (
              <img
                src={houseLogos[t.opiekun_domu]}
                alt={t.opiekun_domu}
                className="student-logo"
              />
            )}

            <h2>{t.tytul} {t.imie} {t.nazwisko}</h2>

            <p>Przedmioty: {t.przedmioty}</p>

            {t.opiekun_domu && <p>Opiekun domu: {t.opiekun_domu}</p>}

          </div>
        ))}

        {filtered.length === 0 && !error && (
          <p>Nie znaleziono nauczyciela.</p>
        )}

      </div>

    </div>
  );
}

export default Teachers;