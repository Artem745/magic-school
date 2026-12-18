import "./styles.css";

import hogwarts from "./assets/hogwarts.jpg";
import gryffindor from "./assets/gryffindor.jpg";
import slytherin from "./assets/slytherin.jpg";
import ravenclaw from "./assets/ravenclaw.jpg";
import hufflepuff from "./assets/hufflepuff.jpg";
import hogwarts1 from "./assets/hogwarts1.jpg";
import hogwarts2 from "./assets/hogwarts2.jpg";

import gryffindorLogo from "./assets/gryffindorLogo.jpg";
import slytherinLogo from "./assets/slytherinLogo.jpg";
import ravenclawLogo from "./assets/ravenclawLogo.jpg";
import hufflepuffLogo from "./assets/hufflepuffLogo.jpg";

const houses = [
  {
    id: "gryffindor",
    name: "Gryffindor",
    symbol: "🦁",
    logo: gryffindorLogo,
    founder: "Godryk Gryffindor",
    colors: "Czerwony i złoty",
    qualities: "Odwaga, męstwo, honor i determinacja.",
    students: "Harry Potter, Hermiona Granger, Ron Weasley",
    history:
      "Gryffindor został założony przez Godryka Gryffindora. Przyjmował uczniów odważnych, dzielnych i gotowych bronić innych. Symbolem domu jest lew.",
    image: gryffindor,
    color: "red"
  },

  {
    id: "slytherin",
    name: "Slytherin",
    symbol: "🐍",
    logo: slytherinLogo,
    founder: "Salazar Slytherin",
    colors: "Zielony i srebrny",
    qualities: "Ambicja, spryt, zaradność i determinacja.",
    students: "Draco Malfoy, Severus Snape, Tom Riddle",
    history:
      "Slytherin został założony przez Salazara Slytherina. Dom ceni ambicję, spryt i silną wolę. Symbolem domu jest wąż.",
    image: slytherin,
    color: "green"
  },

  {
    id: "ravenclaw",
    name: "Ravenclaw",
    symbol: "🦅",
    logo: ravenclawLogo,
    founder: "Rowena Ravenclaw",
    colors: "Niebieski i brązowy",
    qualities: "Mądrość, wiedza, inteligencja i kreatywność.",
    students: "Luna Lovegood, Cho Chang, Filius Flitwick",
    history:
      "Ravenclaw został założony przez Rowenę Ravenclaw. Najważniejsze wartości tego domu to wiedza, inteligencja i ciekawość świata. Symbolem jest orzeł.",
    image: ravenclaw,
    color: "blue"
  },

  {
    id: "hufflepuff",
    name: "Hufflepuff",
    symbol: "🦡",
    logo: hufflepuffLogo,
    founder: "Helga Hufflepuff",
    colors: "Żółty i czarny",
    qualities: "Lojalność, cierpliwość, uczciwość i pracowitość.",
    students: "Cedric Diggory, Newt Scamander, Nymphadora Tonks",
    history:
      "Hufflepuff został założony przez Helgę Hufflepuff. Dom ceni uczciwość, lojalność, cierpliwość i ciężką pracę. Symbolem jest borsuk.",
    image: hufflepuff,
    color: "yellow"
  }
];

function App() {
  return (
    <div className="page">

      <div className="stars">
        ✦　·　✧　　✦　·　✧　✦
      </div>

      <header>
        <div className="logo">HOGWARTS</div>

        <nav>
          <a href="#home">Strona główna</a>
          <a href="#houses">Domy</a>
          <a href="#about">O szkole</a>
        </nav>
      </header>

      <main id="home">

        {/* STRONA GŁÓWNA */}

        <section className="hero">

          <div className="side-image left">
            <img src={hogwarts1} alt="Zamek Hogwart" />
          </div>

          <div className="hero-text">

            <p className="subtitle">
              WITAJ W ŚWIECIE MAGII
            </p>

            <h1>Szkoła Magii</h1>

            <p className="hero-description">
              Odkryj tajemnice Hogwartu i poznaj cztery magiczne domy.
            </p>

            <a href="#houses" className="button">
              Odkryj domy
            </a>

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

              <a
                href={`#${house.id}`}
                className={`house-card ${house.color}`}
                key={house.id}
              >

                <div className="house-image">
                  <img src={house.image} alt={house.name} />
                </div>

                <div className="house-info">

                  <img
                    src={house.logo}
                    alt={`Herb ${house.name}`}
                    className="house-logo"
                  />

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

            <article
              className={`detail-section ${house.color}`}
              id={house.id}
              key={house.id}
            >

              <div className="detail-image">
                <img src={house.image} alt={house.name} />
              </div>

              <div className="detail-text">

                <p className="subtitle">DOM HOGWARTU</p>

                <img
                  src={house.logo}
                  alt={`Herb ${house.name}`}
                  className="house-logo detail-logo"
                />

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

                <a href="#houses" className="back-button">
                  ↑ Powrót do domów
                </a>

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

export default App;