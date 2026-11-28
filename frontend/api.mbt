///|
fn list_tasks(
  reply : @rabbita.Emit[Result[@shared.TaskList, Error]],
) -> @rabbita.Cmd {
  @http.get(@shared.tasks_path).expect_json(reply)
}

///|
fn create_task(
  title : String,
  reply : @rabbita.Emit[Result[@shared.Task, Error]],
) -> @rabbita.Cmd {
  @http.post(@shared.tasks_path)
  .with_json(@shared.CreateTask::{ title, })
  .expect_json(reply)
}

///|
fn set_completion(
  id : String,
  completed : Bool,
  reply : @rabbita.Emit[Result[@shared.Task, Error]],
) -> @rabbita.Cmd {
  @http.patch("\{@shared.tasks_path}/\{id}")
  .with_json(@shared.SetTaskCompletion::{ completed, })
  .expect_json(reply)
}

///|
fn request_error(error : Error) -> String {
  match error {
    @http.RequestError(message) if message.has_prefix("HTTP ") =>
      "サーバーエラー（\{message}）"
    _ =>
      "通信に失敗しました。再読み込みして状態を確認してください。"
  }
}
