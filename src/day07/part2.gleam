import common/utils
import gleam/bool
import gleam/dict.{type Dict}
import gleam/float
import gleam/int
import gleam/list
import gleam/result.{try}
import gleam/set
import gleam/string

import snag.{type Result}
import vec/vec2.{Vec2}
import vec/vec2i.{type Vec2i}

import common/run
import day07/input.{type Input, load_input}

/// Matrix that is column-sparse.
type SparseMatrix {
  SparseMatrix(data: List(Dict(Int, Float)), rows: Int, cols: Int)
}

fn mat_new(rows: Int, cols: Int) -> SparseMatrix {
  SparseMatrix([], rows, cols)
}

fn mat_prepend_row(mat: SparseMatrix, row: Dict(Int, Float)) -> SparseMatrix {
  SparseMatrix([row, ..mat.data], mat.rows + 1, mat.cols)
}

fn mat_swap_rows(mat: SparseMatrix, i: Int, j: Int) -> SparseMatrix {
  SparseMatrix(utils.swap(mat.data, i, j), mat.rows, mat.cols)
}

type ColVec =
  List(Float)

type SystemRow =
  #(Dict(Int, Float), Float)

type System {
  System(mat: SparseMatrix, vec: ColVec)
}

fn system_row_to_string(row: SystemRow, row_length: Int) -> String {
  let #(row, val) = row
  int.range(0, row_length + 1, "", fn(acc, col) {
    let cell = dict.get(row, col) |> result.unwrap(0.0)
    acc <> "\t" <> float.to_string(cell)
  })
  <> "\t| "
  <> float.to_string(val)
}

fn system_to_string(sys: System) -> String {
  list.zip(sys.mat.data, sys.vec)
  |> list.map(fn(tup) { system_row_to_string(tup, sys.mat.cols) })
  |> string.join("\n")
}

/// Get a map from variable name to matrix index.
fn get_variables(instructions: Input) -> Dict(String, Int) {
  list.fold(instructions, set.new(), fn(vars, inst) {
    case inst.position {
      input.Absolute(_) -> vars
      input.Relative(other, _) -> set.insert(vars, other)
      input.Between(a, b) -> vars |> set.insert(a) |> set.insert(b)
    }
    |> set.insert(inst.location)
  })
  |> set.to_list()
  |> list.index_map(fn(v, i) { #(v, i) })
  |> dict.from_list()
}

fn instructions_to_system(
  instructions: Input,
  vars: Dict(String, Int),
) -> #(System, System) {
  let var_count = dict.size(vars)
  use #(xsys, ysys), inst <- list.fold(instructions, #(
    System(mat_new(0, var_count), []),
    System(mat_new(0, var_count), []),
  ))

  let assert Ok(lhs_idx) = dict.get(vars, inst.location)

  let #(xrow, xconst, yrow, yconst) = case inst.position {
    input.Absolute(Vec2(x, y)) -> #(
      dict.from_list([#(lhs_idx, 1.0)]),
      x |> int.to_float(),
      dict.from_list([#(lhs_idx, 1.0)]),
      y |> int.to_float(),
    )
    input.Relative(rhs, Vec2(dx, dy)) -> {
      let assert Ok(rhs_idx) = dict.get(vars, rhs)
      #(
        dict.from_list([#(lhs_idx, 1.0), #(rhs_idx, -1.0)]),
        dx |> int.to_float(),
        dict.from_list([#(lhs_idx, 1.0), #(rhs_idx, -1.0)]),
        dy |> int.to_float(),
      )
    }
    input.Between(a, b) -> {
      let assert Ok(a_idx) = dict.get(vars, a)
      let assert Ok(b_idx) = dict.get(vars, b)
      #(
        dict.from_list([#(lhs_idx, 2.0), #(a_idx, -1.0), #(b_idx, -1.0)]),
        0.0,
        dict.from_list([#(lhs_idx, 2.0), #(a_idx, -1.0), #(b_idx, -1.0)]),
        0.0,
      )
    }
  }

  #(
    System(mat_prepend_row(xsys.mat, xrow), [xconst, ..xsys.vec]),
    System(mat_prepend_row(ysys.mat, yrow), [yconst, ..ysys.vec]),
  )
}

/// Return the maximum value in a column, along with its row index.
fn mat_col_max(mat: SparseMatrix, col: Int, start_row: Int) -> #(Float, Int) {
  list.index_fold(mat.data, #(0.0, -1), fn(acc, row, row_idx) {
    use <- bool.guard(row_idx < start_row, acc)
    let #(prev, _) = acc
    let cell = dict.get(row, col) |> result.unwrap(0.0)
    case float.absolute_value(cell) >=. float.absolute_value(prev) {
      True -> #(cell, row_idx)
      False -> acc
    }
  })
}

fn swap_rows(sys: System, from: Int, to: Int) -> System {
  System(mat_swap_rows(sys.mat, from, to), utils.swap(sys.vec, from, to))
}

fn scale_system_row(row: SystemRow, by factor: Float) -> SystemRow {
  let #(mat_row, vec_elem) = row
  let new_mat_row =
    mat_row
    |> dict.map_values(fn(_k, v) { v *. factor })
  #(new_mat_row, vec_elem *. factor)
}

fn add_system_rows(a: SystemRow, b: SystemRow) -> SystemRow {
  let #(mat_row_a, vec_elem_a) = a
  let #(mat_row_b, vec_elem_b) = b

  let mat_row_out =
    dict.fold(mat_row_a, mat_row_b, fn(out, k, v) {
      let sum = v +. { dict.get(mat_row_b, k) |> result.unwrap(0.0) }
      dict.insert(out, k, sum)
    })
  let vec_elem_out = vec_elem_a +. vec_elem_b

  #(mat_row_out, vec_elem_out)
}

// Based off psuedocode from Wikipedia.
fn solve_system_inner(sys: System, h: Int, k: Int) -> System {
  use <- bool.guard(h >= sys.mat.rows || k >= sys.mat.cols, sys)

  let #(max, imax) = mat_col_max(sys.mat, k, h)
  use <- bool.lazy_guard(max == 0.0, fn() { solve_system_inner(sys, h, k + 1) })
  let sys = case imax {
    idx if idx == h -> sys
    idx -> swap_rows(sys, h, idx)
  }

  let pivot_row =
    list.zip(sys.mat.data, sys.vec)
    |> list.drop(h)
    |> list.first()
    |> result.unwrap(#(dict.from_list([]), 0.0))
    |> scale_system_row(1.0 /. max)

  let #(new_mat, new_vec) =
    list.zip(sys.mat.data, sys.vec)
    |> list.index_map(fn(row, row_idx) {
      case row_idx {
        i if i == h -> pivot_row
        _ -> {
          let #(mat_row, _) = row
          let f = {
            dict.get(mat_row, k) |> result.unwrap(0.0)
          }
          use <- bool.guard(f == 0.0, row)
          pivot_row |> scale_system_row(-1.0 *. f) |> add_system_rows(row)
        }
      }
    })
    |> list.unzip()
  let next = System(SparseMatrix(new_mat, sys.mat.rows, sys.mat.cols), new_vec)
  solve_system_inner(next, h + 1, k + 1)
}

fn solve_system(sys: System) -> System {
  solve_system_inner(sys, 0, 0)
}

fn get_rows_for_var(sys: System, var_idx: Int) -> List(SystemRow) {
  list.index_fold(sys.mat.data, [], fn(acc, row, row_idx) {
    case dict.get(row, var_idx) {
      Ok(1.0) -> [#(row, row_idx), ..acc]
      _ -> acc
    }
  })
  |> list.map(fn(row) {
    let #(mat_row, row_idx) = row
    let value =
      list.drop(sys.vec, row_idx) |> list.first() |> result.unwrap(0.0)
    #(mat_row, value)
  })
}

pub fn solve_position(instructions: Input, target: String) -> Result(Vec2i) {
  let vars = get_variables(instructions)
  let #(xsys, ysys) = instructions_to_system(instructions, vars)
  let xsys = solve_system(xsys)
  let ysys = solve_system(ysys)

  use var_idx <- try(
    dict.get(vars, target) |> snag.replace_error(target <> " not found"),
  )
  let var_xrows = get_rows_for_var(xsys, var_idx)
  let var_yrows = get_rows_for_var(ysys, var_idx)

  case var_xrows, var_yrows {
    [], _ | _, [] -> snag.error("No solutions found")
    [#(_, xval)], [#(_, yval)] -> {
      Vec2(xval |> float.round(), yval |> float.round()) |> Ok
    }
    _, _ -> {
      snag.error("Multiple solutions found")
    }
  }
}

pub fn run(instructions: Input) -> Result(Vec2i) {
  solve_position(instructions, "X")
}

pub fn main() {
  run.run_problem(load_input, run)
}
