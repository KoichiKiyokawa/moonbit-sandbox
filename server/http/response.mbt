///|
async fn send(
  conn : @http_core.ServerConnection,
  status : Int32,
  reason : String,
  content_type : String,
  body : Bytes,
  allow? : String,
  close~ : Bool = false,
) -> Unit {
  let headers : Map[@http_core.CaseInsensitiveString, String] = {
    "Content-Type": content_type,
    "Cache-Control": "no-store",
    "X-Content-Type-Options": "nosniff",
    "Content-Security-Policy": "default-src 'self'; object-src 'none'; base-uri 'none'; frame-ancestors 'none'",
  }
  if allow is Some(methods) {
    headers["Allow"] = methods
  }
  if close {
    headers["Connection"] = "close"
  }
  conn.send_response(status, reason, extra_headers=headers)
  conn.write(body)
}

///|
async fn[A : @json.ToJson] send_json(
  conn : @http_core.ServerConnection,
  status : Int32,
  reason : String,
  value : A,
  allow? : String,
  close~ : Bool = false,
) -> Unit {
  send(
    conn,
    status,
    reason,
    "application/json; charset=utf-8",
    @utf8.encode(@json.ToJson::to_json(value).stringify()),
    allow?,
    close~,
  )
}
