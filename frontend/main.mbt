///|
struct App {
  mut tasks : Array[@shared.Task]
  mut busy : Bool
}

///|
fn App::render(self : App) -> Unit {
  render_list(
    () => {
      for task in self.tasks {
        render_task(task.id, task.title, task.completed)
      }
    },
    self.tasks.is_empty(),
  )
}

///|
async fn App::run(self : App, action : async () -> Unit) -> Unit {
  guard !self.busy else { return }
  self.busy = true
  set_busy(true)
  show_status("通信中…", false)
  defer {
    self.busy = false
    set_busy(false)
  }
  action() catch {
    ApiResponseError(message) => show_status(message, true)
    _ =>
      show_status(
        "通信に失敗しました。再読み込みして状態を確認してください。",
        true,
      )
  }
}

///|
async fn App::reload(self : App) -> Unit {
  self.run(() => {
    self.tasks = list_tasks()
    self.render()
    show_status("", false)
  })
}

///|
async fn App::add(self : App, raw_title : String) -> Unit {
  let title = raw_title.trim().to_owned()
  guard !title.is_empty() && title.iter().count() <= 200 else {
    show_status(
      "タイトルは1〜200文字で入力してください。", true,
    )
    return
  }
  self.run(() => {
    let task = create_task(title)
    self.tasks.insert(0, task)
    if self.tasks.length() > 100 {
      ignore(self.tasks.pop())
    }
    clear_submitted_title(raw_title)
    self.render()
    show_status("タスクを追加しました。", false)
  })
}

///|
async fn App::complete(self : App, id : String, completed : Bool) -> Unit {
  self.run(() => {
    let previous = self.tasks.iter().filter(task => task.id == id).next()
    errdefer (if previous is Some(task) { update_checkbox(id, task.completed) })
    let task = set_completion(id, completed)
    self.tasks.map_in_place(existing => {
      if existing.id == id {
        task
      } else {
        existing
      }
    })
    update_checkbox(id, task.completed)
    show_status(
      if task.completed {
        "完了にしました。"
      } else {
        "未完了に戻しました。"
      },
      false,
    )
  })
}

///|
fn main {
  let app : App = { tasks: [], busy: false, }
  bind_events(
    () => @js_async.Promise::from_async(() => app.reload()),
    title => @js_async.Promise::from_async(() => app.add(title)),
    (id, completed) => {
      @js_async.Promise::from_async(() => app.complete(id, completed))
    },
  )
  ignore(@js_async.Promise::from_async(() => app.reload()))
}
