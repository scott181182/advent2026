import common/utils
import gleam/int
import gleam/list

import snag.{type Result}

import common/grid
import common/run
import day03/input.{type Input, load_input}

/// Given a potential square's upper-left corner,
/// find all X-coordinates that could give a valid upper-right corner.
fn get_ur_candidates(
  grid: Input,
  x: Int,
  y: Int,
) -> List(grid.EnumeratedCell(Bool)) {
  let max_size = int.max(grid.width - x + 1, grid.height - y + 1)

  grid
  |> grid.enumerate_subgrid(x + 1, x + max_size, y, y + max_size)
  |> list.filter(fn(ec) { ec.value })
}

/// Given the two upper corners of a potential square,
/// determine if there are matching bottom corners.
fn has_square(grid: Input, x0: Int, y0: Int, x1: Int, y1: Int) -> Bool {
  let dx = x1 - x0
  let dy = y1 - y0

  let br = grid.get_cell(grid, x1 - dy, y1 + dx, False)
  let bl = grid.get_cell(grid, x0 - dy, y0 + dx, False)

  br && bl
}

/// Given a potential square's upper-left corner,
/// find the number of squares anchored on it.
fn process_cell(grid: Input, x: Int, y: Int) -> Int {
  grid
  |> get_ur_candidates(x, y)
  |> list.filter(fn(ec) { has_square(grid, x, y, ec.x, ec.y) })
  |> list.length()
}

pub fn run(input: Input) -> Result(Int) {
  input
  |> grid.enumerate_grid()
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
