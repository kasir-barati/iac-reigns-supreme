// Small Express server that:
//  - In dev: uses Vite's middleware for HMR and on-the-fly SSR.
//  - In prod: serves prebuilt client assets and runs the built SSR bundle.
//
// For any /employee/:id request the server fetches the dummy employee API,
// injects the payload into the HTML, and hydrates on the client.

import fs from "node:fs/promises";
import path from "node:path";
import url from "node:url";
import express from "express";

const __dirname = path.dirname(url.fileURLToPath(import.meta.url));
const isProd = process.env.NODE_ENV === "production";
const port = Number(process.env.PORT ?? 3000);

const EMPLOYEE_API = "https://dummy.restapiexample.com/api/v1/employee";

async function fetchEmployee(id) {
  try {
    const res = await fetch(`${EMPLOYEE_API}/${id}`, {
      // The dummy API is flaky and slow — cap the wait.
      signal: AbortSignal.timeout(5_000),
    });
    if (!res.ok) return { employee: null, error: `HTTP ${res.status}` };
    const body = await res.json();
    return { employee: body.data ?? null };
  } catch (err) {
    return { employee: null, error: err?.message ?? "unknown fetch error" };
  }
}

async function createServer() {
  const app = express();

  let vite;
  let template;
  let renderFn;

  if (!isProd) {
    const { createServer: createViteServer } = await import("vite");
    vite = await createViteServer({
      server: { middlewareMode: true },
      appType: "custom",
    });
    app.use(vite.middlewares);
  } else {
    template = await fs.readFile(
      path.resolve(__dirname, "dist/client/index.html"),
      "utf-8",
    );
    ({ render: renderFn } = await import(
      path.resolve(__dirname, "dist/server/entry-server.js")
    ));
    app.use(
      "/assets",
      express.static(path.resolve(__dirname, "dist/client/assets"), {
        immutable: true,
        maxAge: "1y",
      }),
    );
  }

  app.get("/healthz", (_req, res) => res.type("text/plain").send("ok"));

  app.use("*", async (req, res, next) => {
    try {
      const requestUrl = req.originalUrl;

      // Only /employee/:id needs data.
      let initialData = { employee: null };
      const match = requestUrl.match(/^\/employee\/(\d+)/);
      if (match) {
        initialData = await fetchEmployee(match[1]);
      }

      let html;
      let render;
      if (!isProd) {
        const raw = await fs.readFile(
          path.resolve(__dirname, "index.html"),
          "utf-8",
        );
        html = await vite.transformIndexHtml(requestUrl, raw);
        ({ render } = await vite.ssrLoadModule("/src/entry-server.tsx"));
      } else {
        html = template;
        render = renderFn;
      }

      const appHtml = render(requestUrl, initialData);
      const payload = encodeURIComponent(JSON.stringify(initialData));

      const rendered = html
        .replace("<!--ssr-outlet-->", appHtml)
        .replace("<!--initial-data-->", payload);

      res.status(200).set({ "Content-Type": "text/html" }).end(rendered);
    } catch (err) {
      if (!isProd) vite.ssrFixStacktrace(err);
      next(err);
    }
  });

  app.listen(port, () => {
    console.log(`[dockerized-reactjs] listening on http://0.0.0.0:${port}`);
  });
}

createServer();
