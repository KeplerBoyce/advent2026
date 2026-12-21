import answer
import gleam/bool
import gleam/string
import utils

fn get_inputs(input: String) -> #(String, Int, Int) {
  case utils.lines(input) {
    [first, second, third] -> {
      let seed = string.remove_prefix(first, "Seed: ")
      let start = string.remove_prefix(second, "Password start: ")
      let len = string.remove_prefix(third, "Password length: ")
      #(seed, utils.to_int(start), utils.to_int(len))
    }
    _ -> panic as "Failed to parse input into (seed, start, len)"
  }
}

fn step(prev: String, num: Int) -> String {
  let suffix = string.slice(prev, num - 1, num) |> string.reverse
  prev <> suffix
}

fn get_password(prev: String, num: Int, start: Int, len: Int) -> String {
  use <- bool.guard(
    when: string.length(prev) >= start - 1 + len,
    return: string.slice(prev, start - 1, len),
  )
  get_password(step(prev, num), num + 1, start, len)
}

pub fn part1(input: String) -> answer.Answer {
  let #(seed, start, len) = get_inputs(input)
  get_password(seed, 1, start, len) |> answer.String
}

pub fn part2(_input: String) -> answer.Answer {
  answer.Todo
}
