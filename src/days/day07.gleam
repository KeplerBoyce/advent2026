import answer
import gleam/bool
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{None, Some}
import gleam/order
import gleam/pair
import gleam/result
import gleam/set.{type Set}
import gleam/string
import utils

type Vec2 =
  #(Int, Int)

type Relation {
  Is(pos: Vec2)
  From(source: String, delta: Vec2)
  Between(a: String, b: String)
  Opposite(mid: String, other: String)
}

type RelMap =
  Dict(String, List(Relation))

type Memo =
  Dict(String, Vec2)

/// Helper to make a Between in canonical ordering
fn make_between(a: String, b: String) -> Relation {
  case string.compare(a, b) {
    order.Lt -> Between(a, b)
    _ -> Between(b, a)
  }
}

/// Add a relation to map from this line of input
fn add_constraint(map: RelMap, line: String) -> RelMap {
  let assert Ok(#(node, rest)) = string.split_once(line, " is ")

  let new_entries = {
    // Handle "at" relation
    use <- bool.lazy_guard(when: string.starts_with(rest, "at "), return: fn() {
      let assert Ok(#(x, y)) =
        string.remove_prefix(rest, "at ")
        |> string.split_once(",")
      [#(node, Is(#(utils.to_int(x), utils.to_int(y))))]
    })
    // Handle "between" relation + equivalent "opposite" relation
    use <- bool.lazy_guard(
      when: string.starts_with(rest, "between "),
      return: fn() {
        let assert Ok(#(a, b)) =
          string.remove_prefix(rest, "between ")
          |> string.split_once(" and ")
        [
          #(node, make_between(a, b)),
          #(a, Opposite(node, b)),
          #(b, Opposite(node, a)),
        ]
      },
    )
    // Otherwise, we have a "from" relation, add both directions
    let assert Ok(#(delta, source)) = string.split_once(rest, " from ")
    let assert Ok(#(x, y)) = string.split_once(delta, ",")
    let forwards = From(source, #(utils.to_int(x), utils.to_int(y)))
    let backwards = From(node, #(-utils.to_int(x), -utils.to_int(y)))
    [#(node, forwards), #(source, backwards)]
  }
  // Add new relations to map
  use map, #(node, rel) <- list.fold(over: new_entries, from: map)
  use existing <- dict.upsert(in: map, update: node)
  case existing {
    None -> [rel]
    Some(l) -> [rel, ..l]
  }
}

/// Recursive DFS find location of a node
fn location(
  map: RelMap,
  node: String,
  seen: Set(String),
  memo: Memo,
) -> #(Result(Vec2, Nil), Memo) {
  use <- bool.guard(when: dict.has_key(memo, node), return: #(
    dict.get(memo, node),
    memo,
  ))
  use <- bool.guard(when: set.contains(seen, node), return: #(Error(Nil), memo))
  let seen = set.insert(seen, node)

  let rels = dict.get(map, node)
  use <- bool.guard(when: result.is_error(rels), return: #(Error(Nil), memo))
  let assert Ok(rels) = rels

  let #(res, memo) = {
    use #(acc, memo), rel <- list.fold(over: rels, from: #(Error(Nil), memo))
    // If already found a solution, just return it
    use <- bool.guard(when: result.is_ok(acc), return: #(acc, memo))
    case rel {
      Is(pos) -> #(Ok(pos), memo)
      From(source, delta) -> {
        let #(source_res, memo) = location(map, source, seen, memo)
        let mapped =
          result.map(source_res, fn(s) { #(s.0 + delta.0, s.1 + delta.1) })
        #(mapped, memo)
      }
      Between(a, b) -> {
        let #(a_res, memo) = location(map, a, seen, memo)
        use <- bool.guard(when: result.is_error(a_res), return: #(
          Error(Nil),
          memo,
        ))
        let #(b_res, memo) = location(map, b, seen, memo)
        let combined =
          utils.combine_results(#(a_res, b_res))
          |> result.map(fn(pair) {
            let #(a_loc, b_loc) = pair
            let delta = #(b_loc.0 - a_loc.0, b_loc.1 - a_loc.1)
            #(a_loc.0 + delta.0 / 2, a_loc.1 + delta.1 / 2)
          })
        #(combined, memo)
      }
      Opposite(mid, other) -> {
        let #(mid_res, memo) = location(map, mid, seen, memo)
        use <- bool.guard(when: result.is_error(mid_res), return: #(
          Error(Nil),
          memo,
        ))
        let #(other_res, memo) = location(map, other, seen, memo)
        let combined =
          utils.combine_results(#(mid_res, other_res))
          |> result.map(fn(pair) {
            let #(mid_loc, other_loc) = pair
            let delta = #(mid_loc.0 - other_loc.0, mid_loc.1 - other_loc.1)
            #(mid_loc.0 + delta.0, mid_loc.1 + delta.1)
          })
        #(combined, memo)
      }
    }
  }
  let memo = case res {
    Ok(pos) -> dict.insert(memo, node, pos)
    Error(_) -> memo
  }
  #(res, memo)
}

pub fn part1(input: String) -> answer.Answer {
  let assert Ok(#(x, y)) =
    input
    |> utils.lines
    |> list.fold(from: dict.new(), with: add_constraint)
    |> location("SHOVEL", set.new(), dict.new())
    |> pair.first

  { int.to_string(x) <> "," <> int.to_string(y) }
  |> answer.String
}

/// Helper to replace occurrences of node with new in a relation
fn replace_in_rel(rel: Relation, node: String, new: String) -> Relation {
  case rel {
    Is(_pos) -> rel
    From(source, delta) ->
      case source == node {
        False -> rel
        True -> From(new, delta)
      }
    Between(a, b) ->
      case a == node, b == node {
        False, False -> rel
        False, True -> make_between(a, new)
        True, False -> make_between(new, b)
        True, True -> make_between(new, new)
      }
    Opposite(mid, other) ->
      case mid == node, other == node {
        False, False -> rel
        False, True -> Opposite(mid, new)
        True, False -> Opposite(new, other)
        True, True -> Opposite(new, new)
      }
  }
}

/// Helper to replace all occurrences of a node with a different node name
fn replace(map: RelMap, node: String, new: String) -> RelMap {
  use <- bool.guard(when: node == new, return: map)

  let old_rels = dict.get(map, node) |> result.unwrap([])
  let map = dict.delete(map, node)
  // Merge current node's relations with new node in map
  let map =
    dict.upsert(in: map, update: new, with: fn(existing) {
      case existing {
        None -> old_rels
        Some(l) -> list.append(old_rels, l) |> list.unique
      }
    })
  // Find all relations that use node, replace with new
  use _key_node, rels <- dict.map_values(map)
  use rel <- list.map(rels)
  replace_in_rel(rel, node, new)
}

/// Merge together nodes which must be the same based on their relations
fn compress_step(map: RelMap) -> Result(RelMap, Nil) {
  let inverted = {
    use acc, node, rels <- dict.fold(over: map, from: dict.new())
    use acc, rel <- list.fold(over: rels, from: acc)
    use existing <- dict.upsert(in: acc, update: rel)
    case existing {
      None -> [node]
      Some(l) -> [node, ..l]
    }
  }
  // Find the first relation shared by 2+ distinct nodes and merge them
  dict.fold(over: inverted, from: Error(Nil), with: fn(acc, _rel, nodes) {
    use <- bool.guard(when: result.is_ok(acc), return: acc)
    let nodes =
      list.unique(nodes)
      |> list.sort(fn(a, b) {
        case a == "X", b == "X" {
          True, False -> order.Lt
          False, True -> order.Gt
          _, _ -> string.compare(a, b)
        }
      })
    case nodes {
      [keep, drop, ..] -> Ok(replace(map, drop, keep))
      _ -> Error(Nil)
    }
  })
}

/// Run compress steps until no changes
fn fully_compress(map: RelMap) -> RelMap {
  case compress_step(map) {
    Ok(new_map) -> fully_compress(new_map)
    Error(Nil) -> map
  }
}

pub fn part2(input: String) -> answer.Answer {
  let assert Ok(#(x, y)) =
    input
    |> utils.lines
    |> list.fold(from: dict.new(), with: add_constraint)
    |> fully_compress
    |> location("X", set.new(), dict.new())
    |> pair.first

  { int.to_string(x) <> "," <> int.to_string(y) }
  |> answer.String
}
