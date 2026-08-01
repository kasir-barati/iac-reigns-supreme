import { Link } from "react-router-dom";

export function Landing() {
  return (
    <main>
      <h1>Landing page</h1>
      <p>Server-side rendered React with React Router.</p>
      <p>
        <Link to="/employee/1">Show employee #1 →</Link>
      </p>
    </main>
  );
}
