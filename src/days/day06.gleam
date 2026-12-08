import answer
import gleam/bool
import gleam/deque.{type Deque}
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{None, Some}
import gleam/set.{type Set}
import gleam/string
import utils

type AdjMap =
  Dict(Int, List(Int))

type Coord =
  #(Int, Int)

/// Add the connections from one line of input to the adjmap
fn add_connections(map: AdjMap, line: String) -> AdjMap {
  let assert Ok(#(left, right)) = string.split_once(line, "-")

  let from = int.parse(left) |> utils.unwrap_result
  let to =
    string.split(right, ",")
    |> list.map(with: int.parse)
    |> list.map(with: utils.unwrap_result)

  use map, target <- list.fold(over: to, from: map)
  dict.upsert(in: map, update: from, with: fn(existing) {
    case existing {
      None -> [target]
      Some(l) -> [target, ..l]
    }
  })
  |> dict.upsert(update: target, with: fn(existing) {
    case existing {
      None -> [from]
      Some(l) -> [from, ..l]
    }
  })
}

/// Start with queue containing perimeter of square, last pop from queue must be center
fn get_center(adjmap: AdjMap, q: Deque(Int), seen: Set(Int)) -> Int {
  let assert Ok(#(curr, q)) = deque.pop_front(q)
  use <- bool.guard(when: deque.is_empty(q), return: curr)

  let #(new_q, new_seen) = {
    let assert Ok(neighbors) = dict.get(adjmap, curr)
    list.fold(over: neighbors, from: #(q, seen), with: fn(new_q_seen, n) {
      let #(new_q, new_seen) = new_q_seen
      use <- bool.guard(when: set.contains(new_seen, n), return: new_q_seen)
      #(deque.push_back(new_q, n), set.insert(new_seen, n))
    })
  }
  get_center(adjmap, new_q, new_seen)
}

pub fn part1(input: String) -> answer.Answer {
  let adjmap =
    utils.lines(input)
    |> list.fold(from: dict.new(), with: add_connections)

  let perim =
    dict.filter(in: adjmap, keeping: fn(_k, v) { list.length(v) != 4 })
    |> dict.keys

  get_center(adjmap, deque.from_list(perim), set.from_list(perim))
  |> answer.Int
}

/// Coordinates of nodes 1, 2, and 3 given by problem
const coords = #(#(47, 30), #(29, 59), #(56, 35))

fn dist_step(
  adjmap: AdjMap,
  target: Int,
  q: Deque(#(Int, Int)),
  seen: Set(Int),
) -> Int {
  let assert Ok(#(front, q)) = deque.pop_front(q)
  let #(curr, depth) = front
  use <- bool.guard(when: curr == target, return: depth)

  let #(new_q, new_seen) = {
    let assert Ok(neighbors) = dict.get(adjmap, curr)
    list.fold(over: neighbors, from: #(q, seen), with: fn(new_q_seen, n) {
      let #(new_q, new_seen) = new_q_seen
      use <- bool.guard(when: set.contains(new_seen, n), return: new_q_seen)
      #(deque.push_back(new_q, #(n, depth + 1)), set.insert(new_seen, n))
    })
  }
  dist_step(adjmap, target, new_q, new_seen)
}

/// Recursive BFS to find distance from source to target
fn dist_between(adjmap: AdjMap, from: Int, to: Int) -> Int {
  dist_step(adjmap, to, deque.from_list([#(from, 0)]), set.from_list([from]))
}

fn l1_norm(a: Coord, b: Coord) -> Int {
  int.absolute_value(a.0 - b.0) + int.absolute_value(a.1 - b.1)
}

// Triangulate by testing a diamond shape around coords of node 1 with distance dist1 away
fn triangulate(dists: #(Int, Int, Int), i, j, di, dj, started) -> List(Coord) {
  // If back at start and already started, we've tried all locations
  use <- bool.guard(
    when: i == coords.0.0 - dists.0 && j == coords.0.1 && started,
    return: [],
  )
  // Invert step direction when we reach the corners of the diamond
  let new_di = case int.absolute_value(i - coords.0.0) == dists.0 && started {
    True -> -di
    False -> di
  }
  let new_dj = case int.absolute_value(j - coords.0.1) == dists.0 && started {
    True -> -dj
    False -> dj
  }
  // If dist2 or dist3 don't match, continue to next location
  use <- bool.guard(
    when: l1_norm(#(i, j), coords.1) != dists.1
      || l1_norm(#(i, j), coords.2) != dists.2,
    return: triangulate(dists, i + new_di, j + new_dj, new_di, new_dj, True),
  )
  // Otherwise, we have a possible solution
  list.prepend(
    to: triangulate(dists, i + new_di, j + new_dj, new_di, new_dj, True),
    this: #(i, j),
  )
}

pub fn part2(input: String) -> answer.Answer {
  let adjmap =
    utils.lines(input)
    |> list.fold(from: dict.new(), with: add_connections)

  // Get distances from node 2026 to 1, 2, and 3
  let dist1 = dist_between(adjmap, 2026, 1)
  let dist2 = dist_between(adjmap, 2026, 2)
  let dist3 = dist_between(adjmap, 2026, 3)

  let possiblities = {
    triangulate(
      #(dist1, dist2, dist3),
      coords.0.0 - dist1,
      coords.0.1,
      1,
      1,
      False,
    )
    |> list.map(fn(c) { int.to_string(c.0) <> "," <> int.to_string(c.1) })
    |> string.join("\n")
  }
  { "Possiblities:\n" <> possiblities }
  |> answer.String
}
