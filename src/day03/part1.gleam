import common/utils
import gleam/bool
import gleam/int
import gleam/list
import gleam/result

import snag.{type Result}

import common/run
import day03/input.{type Input, load_input}

/// Given a potential square's upper-left corner,
/// find all X-coordinates that could give a valid upper-right corner.
fn get_ur_candidates(grid: Input, x: Int, y: Int) -> List(Int) {
  grid.data
  |> list.drop(y)
  |> list.first()
  |> result.unwrap([])
  |> list.drop(x + 1)
  |> list.index_map(fn(cell, i) { #(cell, i + x + 1) })
  |> list.filter(fn(t) { t.0 })
  |> list.map(fn(t) { t.1 })
}

/// Given the two upper corners of a potential square,
/// determine if there are matching bottom corners.
fn has_square(grid: Input, x1: Int, y: Int, x2: Int) -> Bool {
  let size = x2 - x1 + 1
  use <- bool.guard(y + size > grid.height, False)
  let bottom_row =
    grid.data
    |> list.drop(y + size - 1)
    |> list.first()
    |> result.unwrap([])
    |> list.drop(x1)
    |> list.take(size)

  list.first(bottom_row) |> result.unwrap(False)
  && list.last(bottom_row) |> result.unwrap(False)
}

/// Given a potential square's upper-left corner,
/// find the number of squares anchored on it.
fn process_cell(grid: Input, x: Int, y: Int) -> Int {
  grid
  |> get_ur_candidates(x, y)
  |> list.map(fn(x2) { #(x, y, x2) })
  |> list.filter(fn(t) { has_square(grid, t.0, t.1, t.2) })
  |> list.length()
}

pub fn run(input: Input) -> Result(Int) {
  input
  |> input.enumerate_grid()
  // Filter to cells with a '#' that aren't along the bottom or right edges.
  |> list.filter(fn(ec) {
    ec.value && ec.x < input.width - 1 && ec.y < input.height - 1
  })
  |> utils.parallel_fold(
    0,
    fn(cell) { process_cell(input, cell.x, cell.y) },
    int.add,
    1000,
  )
}

pub fn main() {
  run.try_run_problem(load_input, run)
}
