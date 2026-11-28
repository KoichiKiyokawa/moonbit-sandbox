///|
async fn load_status() -> Unit {
  set_loading(true)
  defer set_loading(false)
  show_status("問い合わせ中…", "")
  try {
    let (response, body) = @http.get(absolute_url(@shared.status_path))
    if response.code == 200 {
      let status : @shared.Status = @json.from_json(body.json())
      show_status(status.message, status.backend)
    } else {
      show_status(
        "HTTP \{response.code}",
        "サーバーがエラーを返しました。",
      )
    }
  } catch {
    _ =>
      show_status(
        "通信エラー", "サーバーとの通信または応答の読み取りに失敗しました。",
      )
  }
}

///|
fn main {
  on_request(() => @js_async.Promise::from_async(load_status))
}
