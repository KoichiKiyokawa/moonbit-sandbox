///|
async fn static_assets(directory : String) -> @moonback.Middleware {
  let assets = Map([])
  for name in ["index.html", "frontend.js", "styles.css"] {
    let contents = @fs.read_file("\{directory}/\{name}")
    assets["/\{name}"] = contents.binary()
  }
  @static_files.from_assets(assets, rewrite_trailing_slash_index=true)
}
