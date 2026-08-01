import { useEffect, useState } from "react";
import { useNavigate } from "react-router-dom";
import { listUsers, type User } from "../api";

export function UsersList() {
  const navigate = useNavigate();
  const [users, setUsers] = useState<User[] | null>(null);
  const [err, setErr] = useState<string | null>(null);

  useEffect(() => {
    listUsers()
      .then(setUsers)
      .catch((e) => setErr(String(e)));
  }, []);

  return (
    <main style={{ fontFamily: "system-ui", padding: "2rem" }}>
      <h1>Users</h1>
      {err && <p style={{ color: "crimson" }}>Error: {err}</p>}
      {!users && !err && <p>Loading…</p>}
      {users && (
        <table style={{ borderCollapse: "collapse", width: "100%" }}>
          <thead>
            <tr>
              <th align="left" style={{ borderBottom: "1px solid #999", padding: 8 }}>ID</th>
              <th align="left" style={{ borderBottom: "1px solid #999", padding: 8 }}>Name</th>
              <th align="left" style={{ borderBottom: "1px solid #999", padding: 8 }}>Email</th>
              <th align="left" style={{ borderBottom: "1px solid #999", padding: 8 }}>Job title</th>
            </tr>
          </thead>
          <tbody>
            {users.map((u) => (
              <tr
                key={u.id}
                onClick={() => navigate(`/users/${u.id}`)}
                style={{ cursor: "pointer" }}
              >
                <td style={{ padding: 8, borderBottom: "1px solid #eee" }}>{u.id}</td>
                <td style={{ padding: 8, borderBottom: "1px solid #eee" }}>{u.name}</td>
                <td style={{ padding: 8, borderBottom: "1px solid #eee" }}>{u.email}</td>
                <td style={{ padding: 8, borderBottom: "1px solid #eee" }}>{u.jobTitle}</td>
              </tr>
            ))}
          </tbody>
        </table>
      )}
    </main>
  );
}
