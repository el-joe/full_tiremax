#!/usr/bin/env node
// Local stand-in for the live nginx: HTTP/2 + TLS on :3101 (and plain HTTP on :3102) in front of the production
// preview on :3100, with the same "run page scripts after first paint" rule (IMAGES_PAGESPEED_PLAN.md §9).
// usage: node tools/late-proxy.mjs   then   LH_FLAGS=--ignore-certificate-errors tools/lighthouse.sh https://localhost:3101
import http from "node:http";
import http2 from "node:http2";
import zlib from "node:zlib";
import { execFileSync } from "node:child_process";
import { mkdtempSync, readFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

const dir = mkdtempSync(join(tmpdir(), "tm-cert-"));
execFileSync("openssl", ["req", "-x509", "-newkey", "rsa:2048", "-nodes", "-days", "2", "-subj", "/CN=localhost", "-keyout", join(dir, "k.pem"), "-out", join(dir, "c.pem")], { stdio: "ignore" });

const HOP = new Set(["connection", "keep-alive", "transfer-encoding", "upgrade", "host", "http2-settings", "proxy-connection"]);
const clean = (h) => Object.fromEntries(Object.entries(h).filter(([k]) => !k.startsWith(":") && !HOP.has(k)));

function handle(req, res) {
  const page = !req.url.startsWith("/_next/") && !/\.\w+$/.test(req.url.split("?")[0]);
  const headers = { ...clean(req.headers), host: "localhost:3100", ...(page ? { "accept-encoding": "identity" } : {}) };
  const up = http.request({ host: "localhost", port: 3100, path: req.url, method: req.method, headers }, (r) => {
    const h = clean(r.headers);
    if (!page || !(h["content-type"] || "").includes("text/html")) { res.writeHead(r.statusCode, h); return r.pipe(res); }
    let body = ""; r.setEncoding("utf8"); r.on("data", (c) => (body += c));
    r.on("end", () => {
      // the nginx rule: sub_filter '<script src="/_next/static/chunks/' '<script type="tm/late" data-src="/_next/static/chunks/';
      body = body.replaceAll('<script src="/_next/static/chunks/', '<script type="tm/late" data-src="/_next/static/chunks/');
      delete h["content-length"]; h["content-encoding"] = "gzip";
      res.writeHead(r.statusCode, h); res.end(zlib.gzipSync(body));
    });
  });
  up.on("error", () => { res.writeHead(502); res.end(); });
  req.pipe(up);
}
http2.createSecureServer({ key: readFileSync(join(dir, "k.pem")), cert: readFileSync(join(dir, "c.pem")), allowHTTP1: true }, handle).listen(3101);
http.createServer(handle).listen(3102);
console.log("late-proxy: https://localhost:3101 (h2) and http://localhost:3102 -> :3100");
