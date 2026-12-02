import gleam/int
import gleam/list
import gleam/string

import common/run
import day02/input.{alphabet, load_input}

pub fn run(input: List(Int)) -> Int {
  let alphabet_length = string.length(alphabet)

  input
  |> list.prepend(0)
  |> list.window_by_2()
  |> list.map(fn(t) { t.1 - t.0 })
  |> list.map(fn(d) {
    case d <= 0 {
      True -> d + alphabet_length
      False -> d
    }
  })
  |> int.sum
}

pub fn main() {
  run.run_problem(load_input, run)
}
