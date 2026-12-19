import gryffindor from "./assets/gryffindor.jpg";
import slytherin from "./assets/slytherin.jpg";
import ravenclaw from "./assets/ravenclaw.jpg";
import hufflepuff from "./assets/hufflepuff.jpg";

import gryffindorLogo from "./assets/gryffindorLogo.jpg";
import slytherinLogo from "./assets/slytherinLogo.jpg";
import ravenclawLogo from "./assets/ravenclawLogo.jpg";
import hufflepuffLogo from "./assets/hufflepuffLogo.jpg";

// nazwy domow takie jak w bazie -> logo (uzywane na stronach Uczniowie i Nauczyciele)
export const houseLogos = {
  Gryffindor: gryffindorLogo,
  Slytherin: slytherinLogo,
  Ravenclaw: ravenclawLogo,
  Hufflepuff: hufflepuffLogo
};

// opisy domow na stronie glownej
export const houses = [
  {
    id: "gryffindor",
    name: "Gryffindor",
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