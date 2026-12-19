import { useEffect, useState } from "react";
import { api } from "../api";

function Subjects() {
  const [subjects, setSubjects] = useState([]);
  const [error, setError] = useState("");
  const [selectedYear, setSelectedYear] = useState(null);
  const [selectedSubject, setSelectedSubject] = useState(null);

  useEffect(() => {
    api("/przedmioty").then(setSubjects).catch((e) => setError(e.message));
  }, []);

  // kazdy rok ma swoje przedmioty
  const yearSubjects = subjects.filter((s) => s.rok_nauki === selectedYear);

  return (
    <div className="subjects-page">

      <h1>Przedmioty Hogwartu</h1>

      <p>Poznaj przedmioty nauczane w naszej magicznej szkole.</p>

      {error && <p>{error}</p>}

      {!selectedYear && (
        <div className="years-container">
          {[1, 2, 3, 4, 5, 6, 7].map((year) => (
            <button
              className="year-card"
              key={year}
              onClick={() => setSelectedYear(year)}
            >
              <span>✦</span>
              <h2>{year} rok</h2>
              <p>Zobacz przedmioty</p>
            </button>
          ))}
        </div>
      )}

      {selectedYear && !selectedSubject && (
        <div className="subjects-list">

          <h2>Przedmioty – {selectedYear} rok</h2>

          <div className="subjects-container">
            {yearSubjects.map((subject) => (
              <button
                className="subject-card"
                key={subject.id}
                onClick={() => setSelectedSubject(subject)}
              >
                ✧
                <h3>{subject.nazwa}</h3>
                <p>Zobacz opis →</p>
              </button>
            ))}
          </div>

          <button
            className="back-button"
            onClick={() => setSelectedYear(null)}
          >
            ← Powrót do lat nauki
          </button>

        </div>
      )}

      {selectedSubject && (
        <div className="subject-description">

          <span>✦</span>

          <h2>{selectedSubject.nazwa}</h2>

          <p>{selectedSubject.opis}</p>

          <p>Nauczyciel: {selectedSubject.nauczyciel}</p>

          <button
            className="back-button"
            onClick={() => setSelectedSubject(null)}
          >
            ← Powrót do przedmiotów
          </button>

        </div>
      )}

    </div>
  );
}

export default Subjects;