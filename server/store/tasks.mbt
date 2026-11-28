///|
fn read_task(statement : StatementHandle) -> @shared.Task {
  {
    id: sqlite_column_int64(statement, 0).to_string(),
    title: @utf8.decode_lossy(sqlite_column_text(statement, 1)),
    completed: sqlite_column_int(statement, 2) != 0,
  }
}

///|
fn Store::return_task(
  self : Store,
  statement : StatementHandle,
) -> @shared.Task? raise StoreError {
  guard self.step(statement) else { return None }
  let task = read_task(statement)
  // Finish the statement before reporting the write as successful.
  guard !self.step(statement) else {
    raise StoreError("Expected one affected task")
  }
  Some(task)
}

///|
pub fn Store::list(self : Store) -> Array[@shared.Task] raise StoreError {
  let statement = self.prepare(
    "SELECT id, title, completed FROM tasks ORDER BY id DESC LIMIT 100",
  )
  defer ignore(sqlite_finalize(statement))
  let tasks = []
  while self.step(statement) {
    tasks.push(read_task(statement))
  }
  tasks
}

///|
pub fn Store::create(
  self : Store,
  title : String,
) -> @shared.Task raise StoreError {
  let statement = self.prepare(
    "INSERT INTO tasks (title) VALUES (?1) RETURNING id, title, completed",
  )
  defer ignore(sqlite_finalize(statement))
  let bytes = @utf8.encode(title)
  self.check(
    sqlite_bind_text(statement, 1, bytes, bytes.length()),
    "bind title",
  )
  guard self.return_task(statement) is Some(task) else {
    raise StoreError("Insert did not return a task")
  }
  task
}

///|
pub fn Store::set_completed(
  self : Store,
  id : Int64,
  completed : Bool,
) -> @shared.Task? raise StoreError {
  let statement = self.prepare(
    "UPDATE tasks SET completed = ?1 WHERE id = ?2 RETURNING id, title, completed",
  )
  defer ignore(sqlite_finalize(statement))
  self.check(
    sqlite_bind_int(statement, 1, if completed { 1 } else { 0 }),
    "bind completion",
  )
  self.check(sqlite_bind_int64(statement, 2, id), "bind task ID")
  self.return_task(statement)
}
