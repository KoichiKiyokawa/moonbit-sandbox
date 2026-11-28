///|
pub fn routes(store : @store.Store, assets_dir : String) -> @moonback.Module {
  @moonback.Module(ctx => {
    ctx.add_middleware(response_policy)
    ctx.add_middleware(static_assets(assets_dir))
    ctx.add_middleware(api_errors)

    ctx.get(@shared.status_path, (_request, res) => {
      send_json(res, @shared.Status::{
        message: "MoonBit サーバーに接続できました",
        backend: "MoonBit native",
      })
    })
    ctx.get(@shared.tasks_path, (_request, res) => {
      send_json(res, @shared.TaskList::{ tasks: store.list(), })
    })
    ctx.post(@shared.tasks_path, (request, res) => {
      create_task(request, res, store)
    })
    ctx.add_route(Patch, "\{@shared.tasks_path}/:id", (request, res) => {
      guard request.params.get("id") is Some(segment) &&
        task_id(segment) is Some(id) else {
        send_error(res, 404, "Not found.")
        return
      }
      set_completion(request, res, store, id)
    })
  })
}

///|
fn task_id(segment : StringView) -> Int64? {
  try {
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
