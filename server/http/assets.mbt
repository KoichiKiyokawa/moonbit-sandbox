///|
pub struct Assets {
  priv html : Bytes
  priv script : Bytes
  priv styles : Bytes
}

///|
pub async fn Assets::load(directory : String) -> Assets {
  {
    html: @fs.read_binary("\{directory}/index.html"),
    script: @fs.read_binary("\{directory}/frontend.js"),
    styles: @fs.read_binary("\{directory}/styles.css"),
  }
}
