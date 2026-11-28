///|
async test "tasks persist across reopening and migration runs once" {
  let directory = @fs.tmpdir(prefix="moonbit-sandbox-")
  defer @fs.remove(directory, recursive=true)
  let path = "\{directory}/tasks.sqlite3"
  {
    let store = @store.Store::open(path)
    defer store.close()
    assert_eq(store.list().length(), 0)
    let first = store.create("日本語と O'Reilly 🧪")
    assert_eq(first.title, "日本語と O'Reilly 🧪")
    assert_false(first.completed)
    let second = store.create("Latest")
    assert_eq(store.list()[0].id, second.id)
    let updated = store.set_completed(1L, true).unwrap()
    assert_true(updated.completed)
    assert_true(store.set_completed(999L, true) is None)
  }
  let reopened = @store.Store::open(path)
  defer reopened.close()
  let tasks = reopened.list()
  assert_eq(tasks.length(), 2)
  assert_eq(tasks[1].title, "日本語と O'Reilly 🧪")
  assert_true(tasks[1].completed)
  let reopened_task = reopened.set_completed(1L, false).unwrap()
  assert_false(reopened_task.completed)
}
