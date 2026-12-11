import gleam/list

import common/run
import day11/input.{type Input, type Instruction, Instruction, load_input}

fn run_instruction(acc: Int, inst: Instruction) -> Int {
  case inst {
    Instruction(_, input.LessThan(cond)) if acc >= cond -> acc
    Instruction(_, input.GreaterThan(cond)) if acc <= cond -> acc
    Instruction(input.Add(amt), _) -> acc + amt
    Instruction(input.Subtract(amt), _) -> amt - acc
  }
}

pub fn run(input: Input) -> Int {
  list.fold(input, 2026, run_instruction)
}

pub fn main() {
  run.run_problem(load_input, run)
}
