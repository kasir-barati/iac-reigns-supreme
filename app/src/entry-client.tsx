import { hydrateRoot } from "react-dom/client";
import { BrowserRouter } from "react-router-dom";
import { App } from "./App";
import type { InitialData } from "./types";

// Read the SSR-injected payload so the client can hydrate with the same data
// the server rendered with.
declare global {
  interface Window {
    __INITIAL_DATA__: string;
  }
}

let initialData: InitialData = { employee: null };
try {
  initialData = JSON.parse(decodeURIComponent(window.__INITIAL_DATA__));
} catch {
  /* ignore — fresh navigation, no server data */
}

hydrateRoot(
  document.getElementById("root")!,
  <BrowserRouter>
    <App initialData={initialData} />
  </BrowserRouter>,
);
