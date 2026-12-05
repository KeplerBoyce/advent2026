import answer
import gleam/dict
import gleam/int
import gleam/list
import utils

pub fn part1(input: String) -> answer.Answer {
  let lines = utils.lines(input)

  utils.counts_dict(lines)
  |> dict.to_list
  |> list.sort(by: fn(a, b) { int.compare(b.1, a.1) })
  |> list.take(3)
  |> list.filter_map(with: fn(x) { int.parse(x.0) })
  |> list.fold(from: 1, with: fn(acc, x) { acc * x })
  |> answer.Int
}

pub fn part2(input: String) -> answer.Answer {
  let lines = utils.lines(input)

  utils.counts_dict(lines)
  |> dict.to_list
  |> list.sort(by: fn(a, b) { int.compare(a.1, b.1) })
  |> list.take(3)
  |> list.filter_map(with: fn(x) { int.parse(x.0) })
  |> list.fold(from: 1, with: fn(acc, x) { acc * x })
  |> answer.Int
}
