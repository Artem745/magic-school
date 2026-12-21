import { useState } from "react";
import { Routes, Route, Link } from "react-router-dom";
import "./styles.css";

import hogwarts1 from "./assets/hogwarts1.jpg";
import hogwarts2 from "./assets/hogwarts2.jpg";

import { houses } from "./houses";
import Students from "./pages/Students";
import Teachers from "./pages/Teachers";
import Subjects from "./pages/Subjects";
import Grades from "./pages/Grades";
import Spells from "./pages/Spells";
import HouseReport from "./pages/HouseReport";
import UserSwitcher from "./UserSwitcher";

function Home() {
  const [menuOpen, setMenuOpen] = useState(false);

  return (
    <div className="page">
      <div className="stars">✦　·　✧　　✦　·　✧　✦</div>

      <header>
        <div className="logo">HOGWARTS</div>

        <nav>
          <a href="#home">Strona główna</a>
          <a href="#houses">Domy</a>
          <a href="#about">O szkole</a>

          <div className="menu-container">
            <button className="menu-button" onClick={() => setMenuOpen(!menuOpen)}>
              Dziennik ucznia ⌄
            </button>

            {menuOpen && (
              <div className="dropdown-menu">
                <Link to="/uczniowie" onClick={() => setMenuOpen(false)}>Uczniowie</Link>
                <Link to="/nauczyciele" onClick={() => setMenuOpen(false)}>Nauczyciele</Link>
                <Link to="/przedmioty" onClick={() => setMenuOpen(false)}>Przedmioty</Link>
                <Link to="/oceny" onClick={() => setMenuOpen(false)}>Oceny</Link>
                <Link to="/zaklecia" onClick={() => setMenuOpen(false)}>Zaklęcia</Link>
                <Link to="/raport-domu" onClick={() => setMenuOpen(false)}>Raport domu</Link>
              </div>
            )}
          </div>
        </nav>
      </header>

      <main id="home">
        {/* STRONA GŁÓWNA */}
        <section className="hero">
          <div className="side-image left">
            <img src={hogwarts1} alt="Zamek Hogwart" />
          </div>

          <div className="hero-text">
            <p className="subtitle">WITAJ W ŚWIECIE MAGII</p>
            <h1>Szkoła Magii</h1>
            <p className="hero-description">
              Odkryj tajemnice Hogwartu i poznaj cztery magiczne domy.
            </p>
            <a href="#houses" className="button">Odkryj domy</a>
          </div>

          <div className="side-image right">
            <img src={hogwarts2} alt="Hogwart" />
          </div>
        </section>

        {/* CZTERY DOMY */}
        <section className="houses-section" id="houses">
          <p className="subtitle">HOGWARTS SCHOOL</p>
          <h2>Cztery domy Hogwartu</h2>
          <p className="section-description">
            Każdy dom ma swoją historię, wartości i wyjątkowy charakter.
          </p>

          <div className="house-container">
            {houses.map((house) => (
              <a href={`#${house.id}`} className={`house-card ${house.color}`} key={house.id}>
                <div className="house-image">
                  <img src={house.image} alt={house.name} />
                </div>

                <div className="house-info">
                  <img src={house.logo} alt={`Herb ${house.name}`} className="house-logo" />
                  <h3>{house.name}</h3>
                  <p>{house.qualities}</p>
                  <small>Dowiedz się więcej ↓</small>
                </div>
              </a>
            ))}
          </div>
        </section>

        {/* SZCZEGÓŁY DOMÓW */}
        <section className="house-details">
          {houses.map((house) => (
            <article className={`detail-section ${house.color}`} id={house.id} key={house.id}>
              <div className="detail-image">
                <img src={house.image} alt={house.name} />
              </div>

              <div className="detail-text">
                <p className="subtitle">DOM HOGWARTU</p>
                <img src={house.logo} alt={`Herb ${house.name}`} className="house-logo detail-logo" />
                <h2>{house.name}</h2>

                <h3>Historia domu</h3>
                <p>{house.history}</p>

                <h3>Założyciel</h3>
                <p>{house.founder}</p>

                <h3>Kolory domu</h3>
                <p>{house.colors}</p>

                <h3>Cechy uczniów</h3>
                <p>{house.qualities}</p>

                <h3>Znani uczniowie</h3>
                <p>{house.students}</p>

                <a href="#houses" className="back-button">↑ Powrót do domów</a>
              </div>
            </article>
          ))}
        </section>

        {/* O SZKOLE */}
        <section className="about" id="about">
          <h2>Magia zaczyna się tutaj</h2>
          <p>
            Hogwart to wyjątkowa szkoła, w której młodzi czarodzieje
            uczą się magii, poznają przyjaciół i odkrywają swoje talenty.
          </p>
        </section>
      </main>

      <footer>
        <p>HOGWARTS • SZKOŁA MAGII</p>
      </footer>
    </div>
  );
}

function App() {
  return (
    <>
      <UserSwitcher />
      <Routes>
        <Route path="/" element={<Home />} />
        <Route path="/uczniowie" element={<Students />} />
        <Route path="/nauczyciele" element={<Teachers />} />
        <Route path="/przedmioty" element={<Subjects />} />
        <Route path="/oceny" element={<Grades />} />
        <Route path="/zaklecia" element={<Spells />} />
        <Route path="/raport-domu" element={<HouseReport />} />
      </Routes>
    </>
  );
}

export default App;
