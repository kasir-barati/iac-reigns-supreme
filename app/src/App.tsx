import { Link, Route, Routes } from "react-router-dom";
import type { InitialData } from "./types";
import { Landing } from "./pages/Landing";
import { EmployeePage } from "./pages/Employee";

type Props = {
  initialData: InitialData;
};

export function App({ initialData }: Props) {
  return (
    <div style={{ fontFamily: "system-ui", padding: "2rem" }}>
      <nav>
        <Link to="/">Home</Link> · <Link to="/employee/1">Employee #1</Link>
      </nav>
      <Routes>
        <Route path="/" element={<Landing />} />
        <Route path="/employee/:id" element={<EmployeePage data={initialData} />} />
      </Routes>
    </div>
  );
}
