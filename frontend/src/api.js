export function getUser() {
  try {
    return JSON.parse(localStorage.getItem("uzytkownik"));
  } catch {
    return null;
  }
}

export async function api(path, body) {
  const user = getUser();
  const headers = user ? { "X-Rola": user.rola, "X-Id": String(user.id) } : {};
  const options = { headers };
  if (body !== undefined) {
    options.method = "POST";
    headers["Content-Type"] = "application/json";
    options.body = JSON.stringify(body);
  }
  const res = await fetch(`/api${path}`, options);
  if (!res.ok) {
    const err = await res.json().catch(() => ({}));
    throw new Error(typeof err.detail === "string" ? err.detail : "Niepoprawne dane");
  }
  return res.json();
}