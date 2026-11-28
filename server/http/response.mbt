///|
let response_policy : @moonback.Middleware = @moonback.Middleware(next => {
  (request, response) => {
    next(
      request,
      @moonback.Responder((status, headers) => {
        let headers = headers.to_mut()
        headers.set("Cache-Control", "no-store")
        headers.set("X-Content-Type-Options", "nosniff")
        headers.set(
          "Content-Security-Policy", "default-src 'self'; object-src 'none'; base-uri 'none'; frame-ancestors 'none'",
        )
        response.respond(status~, headers~)
      }),
    )
  }
})

///|
async fn[A : @json.ToJson] send_json(
  res : @moonback.Responder,
  value : A,
  status~ : Int32 = 200,
) -> Unit {
  res.send_json(@json.ToJson::to_json(value), status~)
}

///|
async fn send_error(
  res : @moonback.Responder,
  status : Int32,
  message : String,
  headers~ : Map[String, String] = Map([]),
) -> Unit {
  res.send_json(
    @json.ToJson::to_json(@shared.ApiError::{ message, }),
    status~,
    headers~,
  )
}

///|
async fn send_early_error(
  res : @moonback.Responder,
  status : Int32,
  message : String,
) -> Unit {
  let json = @json.ToJson::to_json(@shared.ApiError::{ message, })
  let bytes = @utf8.encode(json.stringify())
  // A cancelled body read can stop MoonBack from finalizing its response.
  let writer = res.respond(status~, headers={
    "Content-Type": "application/json",
    "Content-Length": bytes.length().to_string(),
    "Connection": "close",
  })
  writer.write(bytes)
  writer.flush()
}

///|
priv suberror UnmatchedRoute

///|
let api_errors : @moonback.Middleware = @moonback.Middleware(next => {
  (req, res) => {
    next(
      req,
      @moonback.Responder((status, headers) => {
        // MoonBack's default handler sends a 404 with an empty body.
        if status == 404 && headers.get("Content-Type") is None {
          raise UnmatchedRoute
        }
        res.respond(status~, headers~)
      }),
    ) catch {
      UnmatchedRoute => route_error(req, res)
      RequestFailure(status, message, true) =>
        send_early_error(res, status, message)
      RequestFailure(status, message, false) => send_error(res, status, message)
      @store.StoreError(message) => {
        println("SQLite error: \{message}")
        send_error(res, 500, "Could not access the task database.")
      }
      error => raise error
    }
  }
})

///|
async fn route_error(
  req : @moonback.Request,
  res : @moonback.Responder,
) -> Unit {
  let prefix = "\{@shared.tasks_path}/"
  let allowed = if req.path == @shared.tasks_path {
    Some("GET, POST")
  } else if req.path.has_prefix(prefix) &&
    task_id(req.path[prefix.length():]) is Some(_) {
    Some("PATCH")
  } else {
    None
  }
  match allowed {
    Some(allow) =>
      send_error(res, 405, "Method not allowed.", headers={ "Allow": allow })
    None => send_error(res, 404, "Not found.")
  }
}
