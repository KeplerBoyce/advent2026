import answer
import argv
import days/day01
import days/day02
import days/day03
import days/day04
import days/day05
import days/day06
import days/day07
import days/day08
import days/day09
import days/day10
import days/day11
import days/day12
import gleam/int
import gleam/io
import gleam/list
import simplifile

type SolutionFn =
  fn(String) -> answer.Answer

type Day {
  Day(num: Int, filename: String, part1: SolutionFn, part2: SolutionFn)
}

const all_days: List(Day) = [
  Day(1, "inputs/day01.txt", day01.part1, day01.part2),
  Day(2, "inputs/day02.txt", day02.part1, day02.part2),
  Day(3, "inputs/day03.txt", day03.part1, day03.part2),
  Day(4, "inputs/day04.txt", day04.part1, day04.part2),
  Day(5, "inputs/day05.txt", day05.part1, day05.part2),
  Day(6, "inputs/day06.txt", day06.part1, day06.part2),
  Day(7, "inputs/day07.txt", day07.part1, day07.part2),
  Day(8, "inputs/day08.txt", day08.part1, day08.part2),
  Day(9, "inputs/day09.txt", day09.part1, day09.part2),
  Day(10, "inputs/day10.txt", day10.part1, day10.part2),
  Day(11, "inputs/day11.txt", day11.part1, day11.part2),
  Day(12, "inputs/day12.txt", day12.part1, day12.part2),
]

fn run_day(day: Day) -> Nil {
  io.println("--- Running day " <> int.to_string(day.num) <> " ---")
  case simplifile.read(day.filename) {
    Ok(input) -> {
      io.println("Part 1: " <> day.part1(input) |> answer.map_answer)
      io.println("Part 2: " <> day.part2(input) |> answer.map_answer)
    }
    Error(_) -> {
      io.println("No input found")
    }
  }
}

pub fn main() -> Nil {
  case argv.load().arguments {
    ["all"] -> list.each(all_days, run_day)
    [day_str] ->
      case int.parse(day_str) {
        Ok(n) ->
          case list.find(all_days, fn(d) { d.num == n }) {
            Ok(day) -> run_day(day)
            Error(_) ->
              io.println(
                "No implementation found for day \"" <> day_str <> "\"",
              )
          }
        Error(_) ->
          io.println(
            "Failed to parse day argument \"" <> day_str <> "\" as integer",
          )
      }
    _ -> io.println("Usage: gleam run <day number|all>")
  }
}
