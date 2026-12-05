import answer
import gleam/bool
import gleam/int
import gleam/list
import gleam/set.{type Set}
import gleam/string
import utils

type Button {
  Num(Int)
  Mult(Int)
  Div(Int)
  Replace(from: Int, to: Int)
  Oct
  Backspace
}

/// Extract leading digit from String as Int
fn parse_start_digit(str: String) -> Int {
  str
  |> string.first
  |> utils.unwrap_result
  |> int.parse
  |> utils.unwrap_result
}

/// Parse String into Button type
fn parse_button(str: String) -> Button {
  use <- bool.guard(when: str == "[oct]", return: Oct)
  use <- bool.guard(when: str == "[bksp]", return: Backspace)

  let rest = case str {
    "[" <> rest -> rest
    _ -> panic as { "Invalid button string: " <> str }
  }
  case rest {
    "*" <> rest -> Mult(parse_start_digit(rest))
    "/" <> rest -> Div(parse_start_digit(rest))
    rest -> {
      let #(a, rest) = string.pop_grapheme(rest) |> utils.unwrap_result
      let a = int.parse(a) |> utils.unwrap_result

      case rest {
        "->" <> rest -> Replace(from: a, to: parse_start_digit(rest))
        _ -> Num(a)
      }
    }
  }
}

/// Find resulting number after pressing button with starting value of curr
fn apply_button(curr: Int, button: Button) -> Int {
  case button {
    Num(x) -> 10 * curr + x
    Mult(x) -> curr * x
    Div(x) -> curr / x
    Replace(from, to) -> {
      curr
      |> int.to_string
      |> string.replace(int.to_string(from), int.to_string(to))
      |> int.parse
      |> utils.unwrap_result
    }
    Oct -> {
      curr
      |> int.to_base8
      |> int.parse
      |> utils.unwrap_result
    }
    Backspace -> {
      let backspace = fn(str: String) {
        case str {
          "" -> "0"
          x -> x
        }
      }
      curr
      |> int.to_string
      |> string.drop_end(1)
      |> backspace
      |> int.parse
      |> utils.unwrap_result
    }
  }
}

pub fn part1(input: String) -> answer.Answer {
  let buttons =
    input
    |> string.split(" ")
    |> list.map(parse_button)

  // Get list of all trios of buttons, each as a list
  let trios = {
    use button1 <- list.flat_map(buttons)
    use button2 <- list.flat_map(buttons)
    use button3 <- list.map(buttons)
    [button1, button2, button3]
  }

  list.fold(over: trios, from: set.new(), with: fn(seen, trio) {
    let res = list.fold(over: trio, from: 0, with: apply_button)
    set.insert(seen, res)
  })
  |> set.fold(from: 0, with: fn(acc, val) { acc + val })
  |> answer.Int
}

/// Recursive DFS fold over all button sequences; returns final visited set
fn dfs(buttons: List(Button), seen: Set(Int), curr: Int) -> Set(Int) {
  use <- bool.guard(when: set.contains(seen, curr), return: seen)
  let seen = set.insert(seen, curr)
  use seen, button <- list.fold(over: buttons, from: seen)

  let res = apply_button(curr, button)
  use <- bool.guard(when: res >= 10_000, return: seen)
  dfs(buttons, seen, res)
}

pub fn part2(input: String) -> answer.Answer {
  let buttons =
    input
    |> string.split(" ")
    |> list.map(parse_button)

  dfs(buttons, set.new(), 0)
  |> set.fold(from: 0, with: int.add)
  |> answer.Int
}
