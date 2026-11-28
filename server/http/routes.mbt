///|
async fn not_found(conn : @http_core.ServerConnection) -> Unit {
  send_json(conn, 404, "Not Found", @shared.ApiError::{ message: "Not found.", })
}

///|
async fn method_not_allowed(
  conn : @http_core.ServerConnection,
  allow : String,
) -> Unit {
  send_json(
    conn,
    405,
    "Method Not Allowed",
    @shared.ApiError::{ message: "Method not allowed.", },
    allow~,
  )
}

///|
pub async fn handle(
  request : @http_core.RequestHeader,
  conn : @http_core.ServerConnection,
  store : @store.Store,
  assets : Assets,
) -> Unit {
  try {
    match (request.meth, request.path) {
      (Get, "/") =>
        send(conn, 200, "OK", "text/html; charset=utf-8", assets.html)
      (Get, "/frontend.js") =>
        send(conn, 200, "OK", "text/javascript; charset=utf-8", assets.script)
      (Get, "/styles.css") =>
        send(conn, 200, "OK", "text/css; charset=utf-8", assets.styles)
      (Get, path) if path == @shared.status_path =>
        send_json(conn, 200, "OK", @shared.Status::{
          message: "MoonBit サーバーに接続できました",
          backend: "MoonBit native",
        })
      (Get, path) if path == @shared.tasks_path =>
        send_json(conn, 200, "OK", @shared.TaskList::{ tasks: store.list(), })
      (Post, path) if path == @shared.tasks_path =>
        create_task(request, conn, store)
      (_, path) if path == @shared.tasks_path =>
        method_not_allowed(conn, "GET, POST")
      (verb, path) =>
        if task_id(path) is Some(id) {
          match verb {
            Patch => set_completion(request, conn, store, id)
            _ => method_not_allowed(conn, "PATCH")
          }
        } else {
          not_found(conn)
        }
    }
  } catch {
    RequestFailure(error) => request_error(conn, error)
    @store.StoreError(message) => {
      println("SQLite error: \{message}")
      send_json(conn, 500, "Internal Server Error", @shared.ApiError::{
        message: "Could not access the task database.",
      })
    }
    error => raise error
  }
}
