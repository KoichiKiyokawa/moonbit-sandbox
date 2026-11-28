///|
async fn main {
  let config = Config::from_env()
  let assets = @app.Assets::load(config.assets_dir)
  let store = @store.Store::open(config.db_path)
  defer store.close()
  let server = @http.Server(config.address, reuse_addr=true)
  defer server.close()
  println("Listening on http://\{server.local_addr()}")
  server.run_forever(
    (request, connection) => @app.handle(request, connection, store, assets),
    max_connections=128,
  )
}
