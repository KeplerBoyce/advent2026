import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string

pub fn lines(input: String) -> List(String) {
  input |> string.trim_end |> string.split(on: "\n")
}

pub fn chars(input: String) -> List(String) {
  input |> string.trim_end |> string.to_graphemes
}

pub fn counts_dict(items: List(a)) -> Dict(a, Int) {
  list.fold(over: items, from: dict.new(), with: fn(counts, item) {
    dict.upsert(in: counts, update: item, with: fn(existing) {
      case existing {
        Some(count) -> count + 1
        None -> 1
      }
    })
  })
}

pub fn range(from start: Int, to end: Int) -> List(Int) {
  int.range(from: end - 1, to: start - 1, with: [], run: list.prepend)
}

pub fn enumerate(list: List(a)) -> List(#(Int, a)) {
  list.index_map(list, fn(item, idx) { #(idx, item) })
}

pub fn unwrap_opt(from x: Option(a)) -> a {
  case x {
    Some(x) -> x
    None -> panic as "Unwrapped option with None value"
  }
}

pub fn unwrap_result(from x: Result(a, Nil)) -> a {
  case x {
    Ok(x) -> x
    Error(_) -> panic as "Unwrapped result with Error value"
  }
}

pub fn to_int(from s: String) -> Int {
  // Strip leading + if it is there
  let s = string.remove_prefix(s, "+")
  case int.parse(s) {
    Ok(x) -> x
    Error(_) -> panic as "Tried to parse invalid string to int"
  }
}

pub fn combine_results(pair: #(Result(a, Nil), Result(a, Nil))) -> Result(#(a, a), Nil) {
  case pair {
    #(Ok(x), Ok(y)) -> Ok(#(x, y))
    _ -> Error(Nil)
  }
}
