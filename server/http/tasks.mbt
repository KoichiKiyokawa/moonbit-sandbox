///|
priv enum InvalidRequest {
  UnsupportedMediaType
  PayloadTooLarge
  InvalidBody
  InvalidTitle
  RequestTimeout
}

///|
priv suberror RequestFailure {
  RequestFailure(InvalidRequest)
}

///|
async fn[A : @json.FromJson] read_json(
  request : @http_core.RequestHeader,
  conn : @http_core.ServerConnection,
) -> A {
  guard request.headers.get("Content-Type") is Some(content_type) &&
    content_type.to_lower().split(";").next() is Some(media) &&
    media.trim().to_owned() == "application/json" else {
    raise RequestFailure(UnsupportedMediaType)
  }
  let buffer : FixedArray[Byte] = FixedArray::make(4097, b'\x00')
  let size = @async.with_timeout(5000, () => {
    let mut size = 0
    while size < buffer.length() {
      let count = conn.read_into(buffer.mut_view(start=size))
      if count == 0 {
        break
      }
      size += count
    }
    size
  }) catch {
    @async.TimeoutError => raise RequestFailure(RequestTimeout)
    error => raise error
  }
  guard size < buffer.length() else { raise RequestFailure(PayloadTooLarge) }
  @json.from_json(@json.parse(@utf8.decode(Bytes::from_array(buffer[:size])))) catch {
    _ => raise RequestFailure(InvalidBody)
  }
}

///|
async fn create_task(
  request : @http_core.RequestHeader,
  conn : @http_core.ServerConnection,
  store : @store.Store,
) -> Unit {
  let input : @shared.CreateTask = read_json(request, conn)
  let title = input.title.trim().to_owned()
  guard !title.is_empty() &&
    title.iter().count() <= 200 &&
    !title.contains("\u0000") else {
    raise RequestFailure(InvalidTitle)
  }
  send_json(conn, 201, "Created", store.create(title))
}

///|
async fn set_completion(
  request : @http_core.RequestHeader,
  conn : @http_core.ServerConnection,
  store : @store.Store,
  id : Int64,
) -> Unit {
  let input : @shared.SetTaskCompletion = read_json(request, conn)
  match store.set_completed(id, input.completed) {
    Some(task) => send_json(conn, 200, "OK", task)
    None => not_found(conn)
  }
}

///|
fn task_id(path : String) -> Int64? {
  let prefix = "\{@shared.tasks_path}/"
  guard path.has_prefix(prefix) else { return None }
  try {
    let segment = path[prefix.length():]
    let id = @string.parse_int64(segment)
    if id > 0L && id.to_string() == segment.to_owned() {
      Some(id)
    } else {
      None
    }
  } catch {
    _ => None
  }
}

///|
async fn request_error(
  conn : @http_core.ServerConnection,
  error : InvalidRequest,
) -> Unit {
  let (status, reason, message) = match error {
    UnsupportedMediaType =>
      (415, "Unsupported Media Type", "Content-Type must be application/json.")
    PayloadTooLarge =>
      (413, "Payload Too Large", "Request body must be at most 4096 bytes.")
    InvalidBody =>
      (400, "Bad Request", "Request body does not match the JSON schema.")
    RequestTimeout => (408, "Request Timeout", "Request body timed out.")
    InvalidTitle =>
      (
        400, "Bad Request", "Title must contain 1–200 characters and no NUL characters.",
      )
  }
  if error is (UnsupportedMediaType | PayloadTooLarge | RequestTimeout) {
    send_json(conn, status, reason, @shared.ApiError::{ message, }, close=true)
    conn.end_response()
    conn.close()
  } else {
    send_json(conn, status, reason, @shared.ApiError::{ message, })
  }
}
