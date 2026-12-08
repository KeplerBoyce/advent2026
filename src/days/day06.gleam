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

fn get_center(adjmap: AdjMap, q: Deque(Int), seen: Set(Int)) -> Int {
  let assert Ok(#(curr, q)) = deque.pop_front(q)
  use <- bool.guard(when: deque.is_empty(q), return: curr)

  let neighbors = dict.get(adjmap, curr) |> utils.unwrap_result
  let #(new_q, new_seen) =
    list.fold(over: neighbors, from: #(q, seen), with: fn(new_q_seen, n) {
      let #(new_q, new_seen) = new_q_seen
      use <- bool.guard(when: set.contains(new_seen, n), return: #(
        new_q,
        new_seen,
      ))
      #(deque.push_back(new_q, n), set.insert(new_seen, n))
    })
  get_center(adjmap, new_q, new_seen)
}

pub fn part1(input: String) -> answer.Answer {
  let adjmap =
    utils.lines(input)
    |> list.fold(from: dict.new(), with: add_connections)

  let perim =
    dict.filter(in: adjmap, keeping: fn(_k, v) { list.length(v) != 4 })
    |> dict.keys
    |> deque.from_list

  get_center(adjmap, perim, set.new())
  |> answer.Int
}

pub fn part2(_input: String) -> answer.Answer {
  answer.Todo
}
