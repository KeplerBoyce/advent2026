import answer
import gleam/bool
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/string
import utils

type Vec2 =
  #(Int, Int)

type Relation {
  Is(pos: Vec2)
  From(source: String, delta: Vec2)
  Between(a: String, b: String)
}

type RelMap =
  Dict(String, Relation)

/// Add a relation to map from this line of input
fn add_constraint(map: RelMap, line: String) -> RelMap {
  let assert Ok(#(node, rest)) = string.split_once(line, " is ")

  let relation = {
    // Handle "at" relation
    use <- bool.lazy_guard(when: string.starts_with(rest, "at "), return: fn() {
      let assert Ok(#(x, y)) =
        string.remove_prefix(rest, "at ")
        |> string.split_once(",")
      Is(#(utils.to_int(x), utils.to_int(y)))
    })
    // Handle "between" relation
    use <- bool.lazy_guard(
      when: string.starts_with(rest, "between "),
      return: fn() {
        let assert Ok(#(a, b)) =
          string.remove_prefix(rest, "between ")
          |> string.split_once(" and ")
        Between(a, b)
      },
    )
    // Otherwise, we have a "from" relation
    let assert Ok(#(delta, source)) = string.split_once(rest, " from ")
    let assert Ok(#(x, y)) = string.split_once(delta, ",")
    From(source, #(utils.to_int(x), utils.to_int(y)))
  }
  // Add to map
  dict.insert(map, node, relation)
}

/// Recursively find location of a node
fn location(map: RelMap, node: String) -> Vec2 {
  case dict.get(map, node) {
    Ok(Is(pos)) -> pos
    Ok(From(source, delta)) -> {
      let source_loc = location(map, source)
      #(source_loc.0 + delta.0, source_loc.1 + delta.1)
    }
    Ok(Between(a, b)) -> {
      let a_loc = location(map, a)
      let b_loc = location(map, b)
      let delta = #(b_loc.0 - a_loc.0, b_loc.1 - a_loc.1)
      #(a_loc.0 + delta.0 / 2, a_loc.1 + delta.1 / 2)
    }
    Error(_) ->
      panic as { "Node \"" <> node <> "\" doesn't exist in relation map" }
  }
}

pub fn part1(input: String) -> answer.Answer {
  let #(x, y) =
    input
    |> utils.lines
    |> list.fold(from: dict.new(), with: add_constraint)
    |> location("SHOVEL")

  { int.to_string(x) <> "," <> int.to_string(y) }
  |> answer.String
}

pub fn part2(_input: String) -> answer.Answer {
  // let #(x, y) =
  //   input
  //   |> utils.lines
  //   |> list.fold(from: dict.new(), with: add_constraint)
  //   |> location("X")

  // { int.to_string(x) <> "," <> int.to_string(y) }
  // |> answer.String

  answer.Todo
}
