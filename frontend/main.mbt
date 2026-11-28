///|
fn main {
  @rabbita.new(() => {
    let (model, emit) = @rabbita.create_state_with_init(
      init=emit => {
        (
          { title: "", tasks: None, status: Pending, },
          list_tasks(emit.map(result => TasksLoaded(result))),
        )
      },
      update~,
    )
    model.view(model => view(model, emit))
  }).mount("app")
}
