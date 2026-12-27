import assert from "node:assert/strict"
import crypto from "node:crypto"
import fs from "node:fs"
import os from "node:os"
import path from "node:path"
import test from "node:test"
import { cookieHeader, issueToken, parseCookies, setPassword, verifyPassword, verifyToken } from "./auth.mjs"
import { safeNext, trustedRequest } from "./security.mjs"

test("malformed and prototype cookies cannot crash or pollute request parsing", () => {
  const cookies = parseCookies("bad=%E0%A4%A; good=value; __proto__=ignored")
  assert.equal(cookies.good, "value")
  assert.equal(cookies.bad, undefined)
  assert.equal(Object.getPrototypeOf(cookies), null)
  assert.match(cookieHeader("test"), /HttpOnly; SameSite=Strict/)
})

test("redirects stay on the same origin", () => {
  for (const input of ["https://example.com", "//example.com", "/\\example.com", "/\nexample.com", "/__login"]) {
    assert.equal(safeNext(input), "/")
  }
  assert.equal(safeNext("/server/session?foo=bar"), "/server/session?foo=bar")
})

test("HTTP writes and WebSockets reject missing, foreign, and null origins", () => {
  const origin = "http://localhost:2349"
  const req = (method, extra = {}) => ({ method, headers: { host: "localhost:2349", ...extra } })
  assert.equal(trustedRequest(req("GET"), origin), true)
  assert.equal(trustedRequest(req("GET", { host: "example.com:2349" }), origin), false)
  assert.equal(trustedRequest(req("POST"), origin), false)
  assert.equal(trustedRequest(req("POST", { origin }), origin), true)
  for (const foreign of ["http://example.com", "null", "http://localhost:2348"]) {
    assert.equal(trustedRequest(req("POST", { origin: foreign }), origin), false)
    assert.equal(trustedRequest(req("GET", { origin: foreign }), origin, { websocket: true }), false)
  }
  assert.equal(trustedRequest(req("GET"), origin, { websocket: true }), false)
  assert.equal(trustedRequest(req("GET", { origin }), origin, { websocket: true }), true)
  assert.equal(trustedRequest(req("GET", { origin, "sec-fetch-site": "cross-site" }), origin), false)
})

test("password strength, constant-time verification, expiry, tampering, and rotation", () => {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), "opencode-security-"))
  try {
    const file = path.join(dir, "auth.json")
    const password = crypto.randomBytes(24).toString("hex")
    assert.throws(() => setPassword("user", "short", file), /at least 16/)
    const store = setPassword("user", password, file)
    assert.equal(fs.statSync(file).mode & 0o777, 0o600)
    assert.equal(verifyPassword(password, store), true)
    assert.equal(verifyPassword(password + "wrong", store), false)
    const token = issueToken(store)
    assert.equal(verifyToken(store, token), "user")
    assert.equal(verifyToken(store, token + "x"), null)
    assert.equal(verifyToken(store, issueToken(store, -1000)), null)
    const rotated = setPassword("user", crypto.randomBytes(24).toString("hex"), file)
    assert.equal(verifyToken(rotated, token), null)
  } finally {
    fs.rmSync(dir, { recursive: true, force: true })
  }
})
