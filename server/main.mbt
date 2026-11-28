///|
async fn main {
  let config = Config::from_env()
  let store = @store.Store::open(config.db_path)
  defer store.close()
  let app = @moonback.App(
    @app.routes(store, config.assets_dir),
    config=@moonback.Config(max_connections=128),
  )
  defer app.close()
  let server = @http.Server(config.address, reuse_addr=true)
  println("Listening on http://\{server.addr}")
  app.serve(server)
}
