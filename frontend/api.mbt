///|
priv suberror ApiResponseError {
  ApiResponseError(String)
}

///|
fn[A : @json.FromJson] decode_response(
  response : @http.ResponseHeader,
  body : @http.MessageBody,
  expected : Int32,
) -> A raise {
  if response.code != expected {
    let fallback = "サーバーが HTTP \{response.code} を返しました。"
    let message = try {
      let error : @shared.ApiError = @json.from_json(body.json())
      error.message
    } catch {
      _ => fallback
    }
    raise ApiResponseError(message)
  }
  @json.from_json(body.json())
}

///|
async fn list_tasks() -> Array[@shared.Task] {
  let (response, body) = @http.get(absolute_url(@shared.tasks_path))
  let list : @shared.TaskList = decode_response(response, body, 200)
  list.tasks
}

///|
async fn create_task(title : String) -> @shared.Task {
  let payload = @json.ToJson::to_json(@shared.CreateTask::{ title, })
  let (response, body) = @http.post_json(
    absolute_url(@shared.tasks_path),
    payload,
    headers={ "Content-Type": "application/json" },
  )
  decode_response(response, body, 201)
}

///|
async fn set_completion(id : String, completed : Bool) -> @shared.Task {
  let payload = @json.ToJson::to_json(@shared.SetTaskCompletion::{ completed, })
  let (response, body) = @http.request_json(
    Patch,
    absolute_url("\{@shared.tasks_path}/\{id}"),
    payload,
    headers={ "Content-Type": "application/json" },
  )
  decode_response(response, body, 200)
}
