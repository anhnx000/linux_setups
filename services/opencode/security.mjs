// Pure request checks, shared with the security regression tests.
export function safeNext(value, fallback = "/") {
  const next = String(value || "")
  if (!next.startsWith("/") || next.startsWith("//") || /[\\\x00-\x20\x7f]/.test(next) || next.startsWith("/__login")) return fallback
  return next
}

export function trustedRequest(req, canonicalOrigin, { websocket = false } = {}) {
  const origin = new URL(canonicalOrigin)
  if (req.headers.host !== origin.host) return false
  if (req.headers["sec-fetch-site"] === "cross-site") return false
  const supplied = req.headers.origin
  if (supplied !== undefined && supplied !== canonicalOrigin) return false
  if (websocket || !["GET", "HEAD", "OPTIONS"].includes(req.method)) return supplied === canonicalOrigin
  return true
}
