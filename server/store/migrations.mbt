///|
fn Store::schema_version(self : Store) -> Int32 raise StoreError {
  let statement = self.prepare("PRAGMA user_version")
  defer ignore(sqlite_finalize(statement))
  guard self.step(statement) else {
    raise StoreError("Cannot read schema version")
  }
  sqlite_column_int(statement, 0)
}

///|
fn Store::migrate(self : Store) -> Unit raise StoreError {
  self.execute("BEGIN IMMEDIATE")
  errdefer (self.execute("ROLLBACK") catch { _ => () })
  match self.schema_version() {
    0 => {
      let schema =
        #|CREATE TABLE tasks (
        #|  id INTEGER PRIMARY KEY,
        #|  title TEXT NOT NULL CHECK (length(title) BETWEEN 1 AND 200),
        #|  completed INTEGER NOT NULL DEFAULT 0 CHECK (completed IN (0, 1))
        #|) STRICT
      self.execute(schema)
      self.execute("PRAGMA user_version = 1")
    }
    1 => ()
    version => raise StoreError("Unsupported schema version \{version}")
  }
  self.execute("COMMIT")
}
