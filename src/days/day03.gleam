import answer
import gleam/bool
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/string
import utils

type Coord =
  #(Int, Int)

type TreeMap =
  Dict(Coord, Nil)

type Loc {
  Loc(row: Int, col: Int, size: Int)
}

/// Build map of (row, col) to Nil for locations with trees
fn tree_map(input: String) -> TreeMap {
  let lines =
    utils.lines(input)
    |> list.index_map(fn(item, index) { #(index, item) })

  list.fold(over: lines, from: dict.new(), with: fn(map, line) {
    let #(row, line) = line
    let chars =
      string.to_graphemes(line)
      |> list.index_map(fn(item, index) { #(index, item) })

    list.fold(over: chars, from: map, with: fn(map, char) {
      let #(col, char) = char

      case char {
        "#" -> dict.insert(map, #(row, col), Nil)
        "." -> map
        c -> panic as { "Unexpected character in input: " <> c }
      }
    })
  })
}

/// Get dimensions of input
fn dims(input: String) -> #(Int, Int) {
  let lines = utils.lines(input)
  let rows = list.length(lines)
  let assert Ok(first) = list.first(lines)
  let cols = string.length(first)
  #(rows, cols)
}

/// Get list of all valid coordinate + size combinations
fn all_locs(rows: Int, cols: Int) -> List(Loc) {
  use row <- list.flat_map(utils.range(0, rows))
  use col <- list.flat_map(utils.range(0, cols))
  use size <- list.filter_map(utils.range(1, int.min(rows, cols)))

  use <- bool.guard(when: row + size >= rows, return: Error(Nil))
  use <- bool.guard(when: col + size >= cols, return: Error(Nil))
  Ok(Loc(row, col, size))
}

/// Check if location has tree square
fn check_loc(map: TreeMap, loc: Loc) -> Bool {
  dict.has_key(map, #(loc.row, loc.col))
  && dict.has_key(map, #(loc.row, loc.col + loc.size))
  && dict.has_key(map, #(loc.row + loc.size, loc.col))
  && dict.has_key(map, #(loc.row + loc.size, loc.col + loc.size))
}

pub fn part1(input: String) -> answer.Answer {
  let map = tree_map(input)
  let #(rows, cols) = dims(input)
  let locs = all_locs(rows, cols)

  {
    use acc, loc <- list.fold(over: locs, from: 0)
    case check_loc(map, loc) {
      True -> acc + 1
      False -> acc
    }
  }
  |> answer.Int
}

/// Check if location given by 2 corners has a tilted tree square
fn check_tilted_loc(
  map: TreeMap,
  rows: Int,
  cols: Int,
  c1: Coord,
  c2: Coord,
) -> Bool {
  let in_bounds = fn(coord: Coord) {
    coord.0 >= 0 && coord.0 < rows && coord.1 >= 0 && coord.1 < cols
  }
  let dr = c2.0 - c1.0
  let dc = c2.1 - c1.1
  let c3 = #(c1.0 + dc, c1.1 - dr)
  let c4 = #(c2.0 + dc, c2.1 - dr)

  in_bounds(c3)
  && in_bounds(c4)
  && dict.has_key(map, c3)
  && dict.has_key(map, c4)
}

pub fn part2(input: String) -> answer.Answer {
  let map = tree_map(input)
  let #(rows, cols) = dims(input)
  let tree_coords = dict.keys(map)

  let tree_pairs = {
    use c1 <- list.flat_map(tree_coords)
    use c2 <- list.filter_map(tree_coords)
    // Ensure that corners are different and second is down-right of first
    use <- bool.guard(
      when: c1 == c2 || c1.0 >= c2.0 || c1.1 > c2.1,
      return: Error(Nil),
    )
    Ok(#(c1, c2))
  }
  {
    use acc, pair <- list.fold(over: tree_pairs, from: 0)
    case check_tilted_loc(map, rows, cols, pair.0, pair.1) {
      True -> acc + 1
      False -> acc
    }
  }
  |> answer.Int
}
