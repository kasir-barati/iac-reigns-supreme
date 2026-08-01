import { useEffect, useState } from "react";
import { Link, useParams } from "react-router-dom";
import { getUser, type User } from "../api";

export function UserDetail() {
  const { id = "" } = useParams();
  const [user, setUser] = useState<User | null>(null);
  const [err, setErr] = useState<string | null>(null);

  useEffect(() => {
    getUser(id)
      .then(setUser)
      .catch((e) => setErr(String(e)));
  }, [id]);

  return (
    <main style={{ fontFamily: "system-ui", padding: "2rem" }}>
      <p><Link to="/">← Back to list</Link></p>
      <h1>User {id}</h1>
      {err && <p style={{ color: "crimson" }}>Error: {err}</p>}
      {!user && !err && <p>Loading…</p>}
      {user && (
        <ul>
          <li>ID: {user.id}</li>
          <li>Name: {user.name}</li>
          <li>Email: {user.email}</li>
          <li>Job title: {user.jobTitle}</li>
        </ul>
      )}
    </main>
  );
}
