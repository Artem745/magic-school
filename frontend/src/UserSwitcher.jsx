import { useEffect, useState } from "react";
import { api, getUser } from "./api";

// Wybor uzytkownika bez hasla. Po zmianie odswiezamy strone, zeby wszystko
// zaladowalo sie od nowa dla nowego uzytkownika.
function UserSwitcher() {
  const [users, setUsers] = useState([]);
  const user = getUser();

  useEffect(() => {
    api("/uzytkownicy").then(setUsers).catch(() => {});
  }, []);

  function handleChange(e) {
    if (e.target.value) {
      const [rola, id] = e.target.value.split(":");
      localStorage.setItem("uzytkownik", JSON.stringify({ rola, id: Number(id) }));
    } else {
      localStorage.removeItem("uzytkownik");
    }
    window.location.reload();
  }

  return (
    <div className="user-switcher">
      <select value={user ? `${user.rola}:${user.id}` : ""} onChange={handleChange}>
        <option value="">— wybierz użytkownika —</option>
        {users.map((u) => (
          <option key={`${u.rola}:${u.id}`} value={`${u.rola}:${u.id}`}>
            {u.rola === "nauczyciel" ? "Nauczyciel: " : "Uczeń: "}
            {u.nazwa}
          </option>
        ))}
      </select>
    </div>
  );
}

export default UserSwitcher;
