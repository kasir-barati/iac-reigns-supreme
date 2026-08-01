import { Link } from "react-router-dom";

export function About() {
  return (
    <main style={{ fontFamily: "system-ui", padding: "2rem", textAlign: "center" }}>
      <h1>About</h1>
      <p>You navigated here via React Router — S3 static hosting served the same index.html and React took over.</p>
      <p>
        <Link to="/">← Back to landing</Link>
      </p>
    </main>
  );
}
