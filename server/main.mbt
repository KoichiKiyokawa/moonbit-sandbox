///|
async fn send(
  conn : @http.ServerConnection,
  status : Int32,
  reason : String,
  content_type : String,
  body : Bytes,
) -> Unit {
  conn.send_response(status, reason, extra_headers={
    "Content-Type": content_type,
    "Cache-Control": "no-store",
  })
  conn.write(body)
}

///|
async fn main {
  let html = @fs.read_binary("frontend/index.html")
  let script = @fs.read_binary("_build/js/release/build/frontend/frontend.js")
  let port = @env.get_env_var("PORT").unwrap_or("3000")
  let server = @http.Server(@socket.Addr::parse("127.0.0.1:\{port}"))
  defer server.close()
  println("http://\{server.local_addr()}")
  server.run_forever((request, conn) => {
    match (request.meth, request.path) {
      (Get, "/") => send(conn, 200, "OK", "text/html; charset=utf-8", html)
      (Get, "/frontend.js") =>
        send(conn, 200, "OK", "text/javascript; charset=utf-8", script)
      (Get, path) if path == @shared.status_path => {
        let status : @shared.Status = {
          message: "MoonBit サーバーに接続できました",
          backend: "MoonBit native",
        }
        send(
          conn,
          200,
          "OK",
          "application/json; charset=utf-8",
          @utf8.encode(@json.ToJson::to_json(status).stringify()),
        )
      }
      _ =>
        send(conn, 404, "Not Found", "text/plain; charset=utf-8", b"Not found")
    }
  })
}
