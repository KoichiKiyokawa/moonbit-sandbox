#include <moonbit.h>
#include <sqlite3.h>
#include <string.h>

static moonbit_bytes_t copy_text(const void *text, int size) {
  moonbit_bytes_t bytes = moonbit_make_bytes_raw(size);
  if (size > 0) {
    memcpy(bytes, text, (size_t)size);
  }
  return bytes;
}

sqlite3 *sandbox_sqlite_open(const uint8_t *path) {
  sqlite3 *db = NULL;
  if (sqlite3_open_v2((const char *)path, &db,
                      SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, NULL) != SQLITE_OK) {
    sqlite3_close(db);
    return NULL;
  }
  return db;
}

sqlite3_stmt *sandbox_sqlite_prepare(sqlite3 *db, const uint8_t *sql, int size) {
  sqlite3_stmt *statement = NULL;
  if (sqlite3_prepare_v2(db, (const char *)sql, size, &statement, NULL) != SQLITE_OK) {
    return NULL;
  }
  return statement;
}

int sandbox_sqlite_is_null(const void *handle) {
  return handle == NULL;
}

int sandbox_sqlite_bind_text(sqlite3_stmt *statement, int index,
                            const uint8_t *text, int size) {
  return sqlite3_bind_text(statement, index, (const char *)text, size, SQLITE_TRANSIENT);
}

moonbit_bytes_t sandbox_sqlite_column_text(sqlite3_stmt *statement, int column) {
  const unsigned char *text = sqlite3_column_text(statement, column);
  return copy_text(text, text ? sqlite3_column_bytes(statement, column) : 0);
}

moonbit_bytes_t sandbox_sqlite_error(sqlite3 *db) {
  const char *text = sqlite3_errmsg(db);
  return copy_text(text, (int)strlen(text));
}
