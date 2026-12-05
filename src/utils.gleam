import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{None, Some}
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
