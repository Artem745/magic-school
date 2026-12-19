// Wybrany uzytkownik trzymamy w localStorage i doklejamy do kazdego zapytania.

export function getUser() {
  try {
    return JSON.parse(localStorage.getItem("uzytkownik"));
  } catch {
    return null;
  }
}

export async function api(path) {
  const user = getUser();
  const headers = user ? { "X-Rola": user.rola, "X-Id": String(user.id) } : {};
  const res = await fetch(`/api${path}`, { headers });
  if (!res.ok) {
    const err = await res.json().catch(() => ({}));
    throw new Error(err.detail || `Błąd ${res.status}`);
  }
  return res.json();
}
