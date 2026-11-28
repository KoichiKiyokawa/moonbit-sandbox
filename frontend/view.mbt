///|
using @html {
  type Html,
  type Attrs,
  button,
  div,
  form,
  h1,
  h2,
  header,
  input,
  label,
  li,
  main_,
  p,
  section,
  span,
  ul,
}

///|
fn view(model : Model, emit : @rabbita.Emit[Msg]) -> Html {
  let pending = model.status is Pending
  main_([
    header([p(class="app-name", "MoonBit Sandbox"), h1("タスク一覧")]),
    task_form(model.title, pending, emit),
    task_list(model, pending, emit),
  ])
}

///|
fn task_form(title : String, pending : Bool, emit : @rabbita.Emit[Msg]) -> Html {
  form(on_submit=emit(Submit), [
    label(for_="title", "新しいタスク"),
    div(class="form-row", [
      input(
        id="title",
        name="title",
        input_type=Text,
        value=title,
        required=true,
        maxlength=400,
        auto_complete="off",
        placeholder="例：API の動作を確認する",
        on_input=emit.map(value => EditTitle(value)),
      ),
      button(type_="submit", disabled=pending, "追加"),
    ]),
  ])
}

///|
fn task_list(model : Model, pending : Bool, emit : @rabbita.Emit[Msg]) -> Html {
  let items : Map[String, Html] = Map([])
  let empty = if model.tasks is Some(tasks) {
    for task in tasks {
      items[task.id] = task_row(task, pending, emit)
    }
    tasks.is_empty()
  } else {
    false
  }
  section(attrs=Attrs::build().aria_labelledby("list-heading"), [
    div(class="list-heading", [
      div([
        h2(id="list-heading", "最近のタスク"),
        p(class="muted", "新しい順に最大100件"),
      ]),
      button(
        type_="button",
        class="secondary",
        disabled=pending,
        on_click=emit(Reload),
        "再読み込み",
      ),
    ]),
    status_line(model.status),
    p(class="empty", hidden=!empty, "タスクはまだありません。"),
    ul(items),
  ])
}

///|
fn task_row(
  task : @shared.Task,
  pending : Bool,
  emit : @rabbita.Emit[Msg],
) -> Html {
  li(
    label([
      input(
        input_type=Checkbox,
        checked=task.completed,
        attrs=Attrs::build()
          .disabled(pending)
          .on_click(event => {
            // Render the committed value until the server acknowledges the change.
            event.prevent_default()
            emit(SetCompletion(task.id, !task.completed))
          }),
      ),
      span(task.title),
    ]),
  )
}

///|
fn status_line(status : Status) -> Html {
  let message = match status {
    Idle => ""
    Pending => "通信中…"
    Notice(message) | Failed(message) => message
  }
  let attrs = Attrs::build().role("status")
  if status is Failed(_) {
    ignore(attrs.attribute("data-error", "true"))
  }
  p(id="status", attrs~, message)
}
