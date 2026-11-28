///|
#derive(Eq)
priv enum Status {
  Idle
  Pending
  Notice(String)
  Failed(String)
}

///|
#derive(Eq)
priv struct Model {
  title : String
  tasks : Array[@shared.Task]?
  status : Status
}

///|
priv enum Msg {
  Reload
  EditTitle(String)
  Submit
  SetCompletion(String, Bool)
  TasksLoaded(Result[@shared.TaskList, Error])
  TaskCreated(String, Result[@shared.Task, Error])
  CompletionSaved(Result[@shared.Task, Error])
}

///|
fn update(
  model : Model,
  msg : Msg,
  emit : @rabbita.Emit[Msg],
) -> (Model, @rabbita.Cmd) {
  match msg {
    EditTitle(title) => ({ ..model, title, }, @rabbita.none)
    Reload | Submit | SetCompletion(_, _) if model.status is Pending =>
      (model, @rabbita.none)
    Reload =>
      (
        { ..model, status: Pending, },
        list_tasks(emit.map(result => TasksLoaded(result))),
      )
    Submit => {
      let submitted = model.title
      let title = submitted.trim().to_owned()
      if title.is_empty() ||
        title.iter().count() > 200 ||
        title.contains("\u0000") {
        (
          {
            ..model,
            status: Failed(
              "タイトルは1〜200文字で入力してください。",
            ),
          },
          @rabbita.none,
        )
      } else {
        (
          { ..model, status: Pending, },
          create_task(title, emit.map(result => TaskCreated(submitted, result))),
        )
      }
    }
    SetCompletion(id, completed) =>
      (
        { ..model, status: Pending, },
        set_completion(
          id,
          completed,
          emit.map(result => CompletionSaved(result)),
        ),
      )
    TasksLoaded(Ok(list)) =>
      ({ ..model, tasks: Some(list.tasks), status: Idle, }, @rabbita.none)
    TaskCreated(submitted, Ok(task)) => {
      let tasks = [task]
      for existing in model.tasks.unwrap_or([]).iter().take(99) {
        tasks.push(existing)
      }
      let title = if model.title == submitted { "" } else { model.title }
      (
        {
          title,
          tasks: Some(tasks),
          status: Notice("タスクを追加しました。"),
        },
        @rabbita.none,
      )
    }
    CompletionSaved(Ok(task)) => {
      let tasks = model.tasks.map(tasks => {
        tasks.map(existing => {
          if existing.id == task.id {
            task
          } else {
            existing
          }
        })
      })
      let notice = if task.completed {
        "完了にしました。"
      } else {
        "未完了に戻しました。"
      }
      ({ ..model, tasks, status: Notice(notice), }, @rabbita.none)
    }
    TasksLoaded(Err(error))
    | TaskCreated(_, Err(error))
    | CompletionSaved(Err(error)) =>
      ({ ..model, status: Failed(request_error(error)), }, @rabbita.none)
  }
}
