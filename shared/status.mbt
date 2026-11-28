///|
#derive(@json.ToJson, @json.FromJson)
pub(all) struct Status {
  message : String
  backend : String
}

///|
pub let status_path : String = "/api/status"
