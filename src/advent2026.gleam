import gleam/io
import gleam/int
import gleam/list
import days/day01
import utils/answer
import simplifile
import argv

type SolutionFn = fn(String) -> answer.Answer

type Day {
  Day(num: Int, part1: SolutionFn, part2: SolutionFn)
}

const all_days: List(Day) = [
  Day(1, day01.part1, day01.part2)
]

fn run_day(day: Day) -> Nil {
  let assert Ok(input) = simplifile.read("inputs/day01.txt")
  io.println("Part 1: " <> day.part1(input) |> answer.map_answer)
  io.println("Part 2: " <> day.part2(input) |> answer.map_answer)
}

pub fn main() -> Nil {
  case argv.load().arguments {
    ["all"] -> list.each(all_days, run_day)
    [day_str] -> case int.parse(day_str) {
      Ok(n) -> case list.find(all_days, fn(d) { d.num == n }) {
        Ok(day) -> {
          io.println("--- Running day " <> int.to_string(day.num) <> " ---")
          run_day(day)
        }
        Error(_) -> io.println("No implementation found for \"" <> day_str <> "\"")
      }
      Error(_) -> io.println("Failed to parse day argument \"" <> day_str <> "\" as integer")
    }
    _ -> io.println("Usage: gleam run <day number|all>")
  }
}
