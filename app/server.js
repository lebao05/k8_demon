"use strict";

const http = require("node:http");
const os = require("node:os");

const port = Number(process.env.PORT || 3000);
const appName = process.env.APP_NAME || "k8-learning-demo";
const greeting = process.env.GREETING || "Hello from Kubernetes!";
const secretConfigured = Boolean(process.env.DEMO_SECRET);

const server = http.createServer((request, response) => {
  if (request.url === "/healthz" || request.url === "/readyz") {
    response.writeHead(200, { "content-type": "text/plain; charset=utf-8" });
    response.end("ok\n");
    return;
  }

  if (request.url !== "/" && request.url !== "/api/info") {
    response.writeHead(404, { "content-type": "application/json" });
    response.end(JSON.stringify({ error: "Not found" }));
    return;
  }

  const body = {
    app: appName,
    greeting,
    pod: os.hostname(),
    nodeVersion: process.version,
    secretConfigured,
    time: new Date().toISOString(),
    endpoints: ["/", "/api/info", "/healthz", "/readyz"],
  };

  response.writeHead(200, { "content-type": "application/json; charset=utf-8" });
  response.end(`${JSON.stringify(body, null, 2)}\n`);
});

server.listen(port, "0.0.0.0", () => {
  console.log(`${appName} listening on port ${port}`);
});

function shutDown() {
  server.close(() => process.exit(0));
}

process.on("SIGTERM", shutDown);
process.on("SIGINT", shutDown);
