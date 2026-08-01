export type User = {
  id: string;
  name: string;
  email: string;
  jobTitle: string;
};

// VITE_API_URL is baked into the bundle at build time by the GitHub workflow
// (it comes from `terraform output backend_url`).
export const API_URL = import.meta.env.VITE_API_URL ?? "http://localhost:3000";

export async function listUsers(): Promise<User[]> {
  const res = await fetch(`${API_URL}/users`);
  if (!res.ok) throw new Error(`GET /users → ${res.status}`);
  return res.json();
}

export async function getUser(id: string): Promise<User> {
  const res = await fetch(`${API_URL}/users/${id}`);
  if (!res.ok) throw new Error(`GET /users/${id} → ${res.status}`);
  return res.json();
}
