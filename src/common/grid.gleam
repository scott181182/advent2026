import gleam/bool
import gleam/int
import gleam/list
import gleam/result

import snag.{type Result}

import common/utils

pub type Grid(a) {
  Grid(data: List(List(a)), width: Int, height: Int)
}

pub fn from_list(data: List(List(a))) -> Grid(a) {
  let height = list.length(data)
  let width = case list.first(data) {
    Error(_) -> 0
    Ok(row) -> list.length(row)
  }
  Grid(data: data, width: width, height: height)
}

pub fn fill(value: a, width: Int, height: Int) -> Grid(a) {
  Grid(
    data: list.repeat(list.repeat(value, width), height),
    width: width,
    height: height,
  )
}

pub fn get_row(grid: Grid(a), row_idx: Int) -> List(a) {
  grid.data
  |> list.drop(row_idx)
  |> list.first()
  |> result.unwrap([])
}

pub fn get_cell(grid: Grid(a), x: Int, y: Int, default: a) -> a {
  use <- bool.guard(x < 0 || x >= grid.width, default)
  use <- bool.guard(y < 0 || y >= grid.height, default)

  grid
  |> get_row(y)
  |> list.drop(x)
  |> list.first()
  |> result.unwrap(default)
}

pub fn set_cell(grid: Grid(a), x: Int, y: Int, value: a) -> Grid(a) {
  use <- bool.guard(x < 0 || x >= grid.width, grid)
  use <- bool.guard(y < 0 || y >= grid.height, grid)

  Grid(
    grid.data
      |> list.index_map(fn(row, row_idx) {
        use <- bool.guard(row_idx != y, row)
        row
        |> list.index_map(fn(cell, col_idx) {
          use <- bool.guard(col_idx != x, cell)
          value
        })
      }),
    grid.width,
    grid.height,
  )
}

pub fn index_of(grid: Grid(a), value: a) -> Result(#(Int, Int)) {
  grid.data
  |> utils.enumerate()
  |> list.find_map(fn(row_tup) {
    let row = row_tup.0
    let row_idx = row_tup.1
    row
    |> utils.enumerate()
    |> list.find_map(fn(cell_tup) {
      let cell = cell_tup.0
      let col_idx = cell_tup.1
      case cell == value {
        True -> Ok(#(col_idx, row_idx))
        False -> Error("Not found")
      }
    })
  })
  |> snag.replace_error("Not found")
}

pub fn get_row_slice(
  grid: Grid(a),
  row_idx: Int,
  start_col: Int,
  end_col: Int,
) -> List(a) {
  grid
  |> get_row(row_idx)
  |> list.drop(start_col)
  |> list.take(end_col - start_col)
}

pub type EnumeratedCell(a) {
  Cell(value: a, x: Int, y: Int)
}

pub fn enumerate_grid(grid: Grid(a)) -> List(EnumeratedCell(a)) {
  grid.data
  |> list.index_map(fn(row, row_idx) {
    row
    |> list.index_map(fn(cell, col_idx) { Cell(cell, col_idx, row_idx) })
  })
  |> list.flatten()
}

pub fn enumerate_subgrid(
  grid: Grid(a),
  x0: Int,
  x1: Int,
  y0: Int,
  y1: Int,
) -> List(EnumeratedCell(a)) {
  grid.data
  |> utils.enumerate()
  |> list.drop(y0)
  |> list.take(y1 - y0)
  |> list.map(fn(row_tup) {
    row_tup.0
    |> utils.enumerate()
    |> list.drop(x0)
    |> list.take(x1 - x0)
    |> list.map(fn(cell_tup) { Cell(cell_tup.0, cell_tup.1, row_tup.1) })
  })
  |> list.flatten()
}

pub fn windows(
  grid: Grid(a),
  window_width: Int,
  window_height: Int,
) -> List(Grid(a)) {
  list.window(grid.data, window_height)
  |> list.map(fn(rows) { rows |> list.transpose() |> list.window(window_width) })
  |> list.flatten()
  |> list.map(fn(window) {
    Grid(list.transpose(window), window_width, window_height)
  })
}
