///|
extern "js" fn absolute_url(path : String) -> String = "(path) => new URL(path, window.location.href).href"

///|
extern "js" fn bind_events(
  reload : () -> @js_async.Promise[Unit],
  create : (String) -> @js_async.Promise[Unit],
  complete : (String, Bool) -> @js_async.Promise[Unit],
) -> Unit =
  #|(reload, create, complete) => {
  #|  document.getElementById("reload").addEventListener("click", () => reload());
  #|  document.getElementById("create-task").addEventListener("submit", event => {
  #|    event.preventDefault();
  #|    create(document.getElementById("title").value);
  #|  });
  #|  document.getElementById("tasks").addEventListener("change", event => {
  #|    const checkbox = event.target;
  #|    if (checkbox instanceof HTMLInputElement && checkbox.type === "checkbox") {
  #|      complete(checkbox.dataset.taskId, checkbox.checked);
  #|    }
  #|  });
  #|}

///|
extern "js" fn set_busy(busy : Bool) -> Unit =
  #|(busy) => {
  #|  document.getElementById("add").disabled = busy;
  #|  document.getElementById("reload").disabled = busy;
  #|  for (const checkbox of document.querySelectorAll("#tasks input")) {
  #|    checkbox.disabled = busy;
  #|  }
  #|}

///|
extern "js" fn show_status(message : String, failed : Bool) -> Unit =
  #|(message, failed) => {
  #|  const status = document.getElementById("status");
  #|  status.textContent = message;
  #|  status.dataset.error = String(failed);
  #|}

///|
extern "js" fn clear_submitted_title(submitted : String) -> Unit =
  #|(submitted) => {
  #|  const input = document.getElementById("title");
  #|  if (input.value === submitted) input.value = "";
  #|}

///|
extern "js" fn render_list(draw : () -> Unit, empty : Bool) -> Unit =
  #|(draw, empty) => {
  #|  document.getElementById("tasks").replaceChildren();
  #|  document.getElementById("empty").hidden = !empty;
  #|  draw();
  #|}

///|
extern "js" fn render_task(
  id : String,
  title : String,
  completed : Bool,
) -> Unit =
  #|(id, title, completed) => {
  #|  const row = document.getElementById("task-row").content.cloneNode(true);
  #|  const checkbox = row.querySelector("input");
  #|  checkbox.dataset.taskId = id;
  #|  checkbox.checked = completed;
  #|  row.querySelector("span").textContent = title;
  #|  document.getElementById("tasks").append(row);
  #|}

///|
extern "js" fn update_checkbox(id : String, completed : Bool) -> Unit =
  #|(id, completed) => {
  #|  const checkbox = document.querySelector(`#tasks input[data-task-id="${CSS.escape(id)}"]`);
  #|  if (checkbox) checkbox.checked = completed;
  #|}
