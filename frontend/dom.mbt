///|
extern "js" fn absolute_url(path : String) -> String = "(path) => new URL(path, window.location.href).href"

///|
extern "js" fn on_request(load : () -> @js_async.Promise[Unit]) -> Unit =
  #|(load) => {
  #|  const button = document.getElementById("request");
  #|  button.addEventListener("click", () => load());
  #|  button.disabled = false;
  #|}

///|
extern "js" fn set_loading(loading : Bool) -> Unit = "(loading) => { document.getElementById('request').disabled = loading; }"

///|
extern "js" fn show_status(message : String, detail : String) -> Unit =
  #|(message, detail) => {
  #|  document.getElementById("message").textContent = message;
  #|  document.getElementById("detail").textContent = detail;
  #|}
