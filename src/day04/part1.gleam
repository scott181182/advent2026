import common/utils
import gleam/bool
import gleam/dict
import gleam/int
import gleam/list
import gleam/result
import gleam/set

import snag.{type Result}

import common/run
import day04/input.{type Input, type Row, load_input}

fn min_instructions(row: Row) -> Int {
  let color_count = set.size(row.colors)

  // Trivial Case:
  // If there is only 0 or 1 bound colors, we only need 1 instruction.
  use <- bool.guard(color_count <= 1, 1)

  let first_instruction_idx =
    list.first(row.data) |> result.map(fn(tup) { tup.1 }) |> result.unwrap(0)
  let last_instruction_idx =
    list.last(row.data)
    |> result.map(fn(tup) { tup.1 })
    |> result.unwrap(list.length(row.data) - 1)
  let max_instructions = last_instruction_idx - first_instruction_idx + 1

  // Probably Rare Case (small optimization):
  // If all colors are bunched together, that's the answer.
  use <- bool.guard(max_instructions == color_count, max_instructions)
  let possible_instructions = utils.range(color_count, max_instructions + 1)

  list.fold_until(possible_instructions, 1, fn(_, instruction_count) {
    // Map from instruction index in pattern to the color of that instruction.
    let instrs_dict =
      list.fold_until(row.data, dict.new(), fn(instructions, tup) {
        let instr_idx = tup.1 % instruction_count
        case dict.get(instructions, instr_idx) {
          Error(_) -> list.Continue(dict.insert(instructions, instr_idx, tup.0))
          Ok(c) if c == tup.0 -> list.Continue(instructions)
          // Use an empty dict to represent an invalid state (instead of nesting Results),
          // since there is guaranteed to be instructions for a good row that makes it this far.
          Ok(_) -> list.Stop(dict.new())
        }
      })
    case dict.is_empty(instrs_dict) {
      // Instruction dict is not empty, so this is our correct result!
      False -> list.Stop(instruction_count)
      True -> list.Continue(instruction_count)
    }
  })
}

pub fn run(input: Input) -> Int {
  input
  |> list.map(min_instructions)
  |> int.sum()
}

pub fn main() {
  run.run_problem(load_input, run)
}
