///|
#external
type DatabaseHandle

///|
#external
priv type StatementHandle

///|
#borrow(path)
extern "C" fn sqlite_open(path : Bytes) -> DatabaseHandle = "sandbox_sqlite_open"

///|
extern "C" fn database_is_null(db : DatabaseHandle) -> Bool = "sandbox_sqlite_is_null"

///|
extern "C" fn sqlite_close(db : DatabaseHandle) -> Int32 = "sqlite3_close"

///|
extern "C" fn sqlite_busy_timeout(db : DatabaseHandle, ms : Int32) -> Int32 = "sqlite3_busy_timeout"

///|
#borrow(sql)
extern "C" fn sqlite_prepare(
  db : DatabaseHandle,
  sql : Bytes,
  size : Int32,
) -> StatementHandle = "sandbox_sqlite_prepare"

///|
extern "C" fn statement_is_null(statement : StatementHandle) -> Bool = "sandbox_sqlite_is_null"

///|
extern "C" fn sqlite_finalize(statement : StatementHandle) -> Int32 = "sqlite3_finalize"

///|
extern "C" fn sqlite_step(statement : StatementHandle) -> Int32 = "sqlite3_step"

///|
#borrow(value)
extern "C" fn sqlite_bind_text(
  statement : StatementHandle,
  index : Int32,
  value : Bytes,
  size : Int32,
) -> Int32 = "sandbox_sqlite_bind_text"

///|
extern "C" fn sqlite_bind_int(
  statement : StatementHandle,
  index : Int32,
  value : Int32,
) -> Int32 = "sqlite3_bind_int"

///|
extern "C" fn sqlite_bind_int64(
  statement : StatementHandle,
  index : Int32,
  value : Int64,
) -> Int32 = "sqlite3_bind_int64"

///|
extern "C" fn sqlite_column_int(
  statement : StatementHandle,
  column : Int32,
) -> Int32 = "sqlite3_column_int"

///|
extern "C" fn sqlite_column_int64(
  statement : StatementHandle,
  column : Int32,
) -> Int64 = "sqlite3_column_int64"

///|
extern "C" fn sqlite_column_text(
  statement : StatementHandle,
  column : Int32,
) -> Bytes = "sandbox_sqlite_column_text"

///|
extern "C" fn sqlite_error(db : DatabaseHandle) -> Bytes = "sandbox_sqlite_error"

///|
let sqlite_ok = 0

///|
let sqlite_row = 100

///|
let sqlite_done = 101

///|
pub suberror StoreError {
  StoreError(String)
}

///|
pub struct Store {
  priv db : DatabaseHandle
}

///|
fn Store::fail(self : Store, action : String) -> Unit raise StoreError {
  raise StoreError("\{action}: \{@utf8.decode_lossy(sqlite_error(self.db))}")
}

///|
fn Store::check(
  self : Store,
  result : Int32,
  action : String,
) -> Unit raise StoreError {
  if result != sqlite_ok {
    self.fail(action)
  }
}

///|
fn Store::prepare(
  self : Store,
  sql : String,
) -> StatementHandle raise StoreError {
  let bytes = @utf8.encode(sql)
  let statement = sqlite_prepare(self.db, bytes, bytes.length())
  if statement_is_null(statement) {
    self.fail("prepare")
  }
  statement
}

///|
fn Store::step(
  self : Store,
  statement : StatementHandle,
) -> Bool raise StoreError {
  match sqlite_step(statement) {
    result if result == sqlite_row => true
    result if result == sqlite_done => false
    _ => raise StoreError("step: \{@utf8.decode_lossy(sqlite_error(self.db))}")
  }
}

///|
fn Store::execute(self : Store, sql : String) -> Unit raise StoreError {
  let statement = self.prepare(sql)
  defer ignore(sqlite_finalize(statement))
  while self.step(statement) {

  }
}

///|
pub fn Store::open(path : String) -> Store raise StoreError {
  let db = sqlite_open(@utf8.encode("\{path}\u0000"))
  if database_is_null(db) {
    raise StoreError("Could not open SQLite database at \{path}")
  }
  let store = { db, }
  errdefer store.close()
  store.check(sqlite_busy_timeout(db, 250), "set busy timeout")
  store.migrate()
  store
}

///|
pub fn Store::close(self : Store) -> Unit {
  ignore(sqlite_close(self.db))
}
