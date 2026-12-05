import answer
import gleam/bool
import gleam/dict
import gleam/int
import gleam/list.{Continue, Stop}
import gleam/result
import gleam/string
import utils

fn check_length(barcode: String, len: Int) -> Bool {
  let chars = string.to_graphemes(barcode) |> utils.enumerate
  {
    use map, #(idx, char) <- list.try_fold(over: chars, from: dict.new())
    use <- bool.guard(when: char == "?", return: Ok(map))
    let key = int.modulo(idx, len)

    case dict.get(map, key) {
      // Char matches earlier char
      Ok(c) if c == char -> Ok(map)
      // Char does not match earlier char
      Ok(_) -> Error(Nil)
      // Nothing seen yet for this idx
      Error(_) -> Ok(dict.insert(map, key, char))
    }
  }
  |> result.is_ok()
}

fn min_length(barcode: String) -> Int {
  let lens = utils.range(1, string.length(barcode))

  use acc, len <- list.fold_until(over: lens, from: string.length(barcode))
  case check_length(barcode, len) {
    True -> Stop(len)
    False -> Continue(acc)
  }
}

pub fn part1(input: String) -> answer.Answer {
  let lines = utils.lines(input)
  {
    use acc, barcode <- list.fold(over: lines, from: 0)
    acc + min_length(barcode)
  }
  |> answer.Int
}

pub fn part2(input: String) -> answer.Answer {
  utils.lines(input)
  |> string.concat
  |> min_length
  |> answer.Int
}
