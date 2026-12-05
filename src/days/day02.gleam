import answer
import gleam/int
import gleam/list
import gleam/order
import gleam/result
import utils

fn dist(pos: Int, target: String) -> Int {
  let x =
    case target {
      "r" -> -pos
      "o" -> 1 - pos
      "y" -> 2 - pos
      "g" -> 3 - pos
      "b" -> 4 - pos
      "v" -> 5 - pos
      c -> panic as { "Invalid waypoint character: " <> c }
    }
    |> int.modulo(by: 6)
    |> result.unwrap(or: 0)

  case x {
    0 -> 6
    x -> x
  }
}

pub fn part1(input: String) -> answer.Answer {
  let chars = utils.chars(input)

  list.fold(over: chars, from: 0, with: fn(pos, char) { pos + dist(pos, char) })
  |> answer.Int
}

fn parse_waypoint(waypoint: String) -> Int {
  case waypoint {
    "r" -> 0
    "o" -> 5
    "y" -> 4
    "g" -> 3
    "b" -> 2
    "v" -> 1
    c -> panic as { "Invalid waypoint character: " <> c }
  }
}

fn waypoint_order(a: String, b: String) -> order.Order {
  int.compare(parse_waypoint(a), parse_waypoint(b))
}

pub fn part2(input: String) -> answer.Answer {
  let chars =
    utils.chars(input)
    |> list.sort(by: waypoint_order)

  list.fold(over: chars, from: 0, with: fn(pos, char) { pos + dist(pos, char) })
  |> answer.Int
}
