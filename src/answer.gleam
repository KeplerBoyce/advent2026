import gleam/int

pub type Answer {
  Todo
  Int(Int)
  String(String)
}

pub fn map_answer(answer: Answer) -> String {
  case answer {
    Todo -> "Unimplemented"
    Int(n) -> int.to_string(n)
    String(s) -> s
  }
}
