import type { InitialData } from "../types";

type Props = {
  data: InitialData;
};

export function EmployeePage({ data }: Props) {
  if (data.error) {
    return (
      <main>
        <h1>Employee</h1>
        <p>Failed to load employee: {data.error}</p>
      </main>
    );
  }

  const e = data.employee;
  if (!e) {
    return (
      <main>
        <h1>Employee</h1>
        <p>No employee data available.</p>
      </main>
    );
  }

  return (
    <main>
      <h1>Employee #{e.id}</h1>
      <ul>
        <li>Name: {e.employee_name}</li>
        <li>Age: {e.employee_age}</li>
        <li>Salary: {e.employee_salary}</li>
      </ul>
    </main>
  );
}
