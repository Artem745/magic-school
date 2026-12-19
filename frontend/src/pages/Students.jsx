import { useEffect, useState } from "react";
import { api, getUser } from "../api";
import { houseLogos } from "../houses";

// lista domow do filtra: Gryffindor, Slytherin, Ravenclaw, Hufflepuff
const houses = Object.keys(houseLogos);

function Students() {
  const [students, setStudents] = useState([]);
  const [error, setError] = useState("");
  const [search, setSearch] = useState("");
  const [selectedHouse, setSelectedHouse] = useState("Wszystkie");

  useEffect(() => {
    if (!getUser()) {
      setError("Wybierz użytkownika w prawym górnym rogu.");
      return;
    }
    api("/uczniowie").then(setStudents).catch((e) => setError(e.message));
  }, []);

  const filtered = students.filter(
    (s) =>
      `${s.imie} ${s.nazwisko}`.toLowerCase().includes(search.toLowerCase()) &&
      (selectedHouse === "Wszystkie" || s.dom === selectedHouse)
  );

  return (
    <div className="students-page">
      <h1>Uczniowie Hogwartu</h1>
      <p>Lista uczniów naszej magicznej szkoły</p>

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