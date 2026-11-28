///|
priv suberror RequestFailure {
  RequestFailure(Int32, String, Bool)
}

///|
async fn[A : @json.FromJson] read_json(req : @moonback.Request) -> A {
  guard req.headers.get("Content-Type") is Some(content_type) &&
    content_type.to_owned().to_lower().split(";").next() is Some(media) &&
    media.trim().to_owned() == "application/json" else {
    raise RequestFailure(415, "Content-Type must be application/json.", true)
  }

  // Bound the streamed body even when Content-Length is absent.
  let reader = req.body.reader()
  let buffer = FixedArray::make(4097, b'\x00')
  guard @async.with_timeout_opt(5000, () => {
      let mut size = 0
      while size < buffer.length() {
        let count = reader.read(buffer, offset=size)
        if count == 0 {
          break
        }
        size += count
      }
      size
    })
    is Some(size) else {
    raise RequestFailure(408, "Request body timed out.", true)
  }
  guard size < buffer.length() else {
    raise RequestFailure(413, "Request body must be at most 4096 bytes.", true)
  }
  @json.from_json(@json.parse(@utf8.decode(Bytes::from_array(buffer[:size])))) catch {
    _ =>
      raise RequestFailure(
        400, "Request body does not match the JSON schema.", false,
      )
  }
}

///|
async fn create_task(
  req : @moonback.Request,
  res : @moonback.Responder,
  store : @store.Store,
) -> Unit {
  let input : @shared.CreateTask = read_json(req)
  let title = input.title.trim().to_owned()
  guard !title.is_empty() &&
    title.iter().count() <= 200 &&
    !title.contains("\u0000") else {
    raise RequestFailure(
      400, "Title must contain 1–200 characters and no NUL characters.", false,
    )
  }
  send_json(res, store.create(title), status=201)
}

///|
async fn set_completion(
  req : @moonback.Request,
  res : @moonback.Responder,
  store : @store.Store,
  id : Int64,
) -> Unit {
  let input : @shared.SetTaskCompletion = read_json(req)
  match store.set_completed(id, input.completed) {
    Some(task) => send_json(res, task)
    None => send_error(res, 404, "Not found.")
  }
}
