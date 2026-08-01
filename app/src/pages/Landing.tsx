import { Link } from "react-router-dom";

export function Landing() {
  return (
    <main style={{ fontFamily: "system-ui", padding: "2rem", textAlign: "center" }}>
      <h1>Landing page</h1>
      <p>This is a plain React SPA hosted on S3.</p>
      <p>
        <Link to="/about">Go to the About page →</Link>
      </p>
    </main>
  );
}
