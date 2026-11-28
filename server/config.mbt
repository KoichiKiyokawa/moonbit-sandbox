///|
struct Config {
  address : @socket.Addr
  db_path : String
  assets_dir : String
}

///|
fn Config::from_env() -> Config raise {
  let host = @env.get_env_var("HOST").unwrap_or("127.0.0.1")
  let port = @env.get_env_var("PORT").unwrap_or("3000")
  {
    address: @socket.Addr::parse("\{host}:\{port}"),
    db_path: @env.get_env_var("DB_PATH").unwrap_or("tasks.sqlite3"),
    assets_dir: @env.get_env_var("ASSET_DIR").unwrap_or("dist"),
  }
}
