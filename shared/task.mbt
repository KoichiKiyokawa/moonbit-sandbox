///|
#derive(Eq, @json.ToJson, @json.FromJson)
pub(all) struct Task {
  id : String
  title : String
  completed : Bool
}

///|
#derive(@json.ToJson, @json.FromJson)
pub(all) struct TaskList {
  tasks : Array[Task]
}

///|
#derive(@json.ToJson, @json.FromJson)
pub(all) struct CreateTask {
  title : String
}

///|
#derive(@json.ToJson, @json.FromJson)
pub(all) struct SetTaskCompletion {
  completed : Bool
}

///|
#derive(@json.ToJson, @json.FromJson)
pub(all) struct ApiError {
  message : String
}

///|
pub let tasks_path : String = "/api/tasks"
