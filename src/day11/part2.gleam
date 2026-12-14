import gleam/list

import common/run
import day11/input.{type Input, type Instruction, Instruction, load_input}
import day11/intset.{type IntSet}

fn back_solve_operation(op: input.Operation, result: IntSet) -> IntSet {
  case op {
    input.Add(amt) -> intset.set_subtract(result, amt)
    input.Subtract(amt) -> intset.set_subtract_from(result, amt)
  }
}

fn back_solve_instruction(acc: IntSet, inst: Instruction) -> IntSet {
  let next_set = case inst {
    Instruction(op, input.Always) -> back_solve_operation(op, acc)
    Instruction(op, cond) -> {
      let noops = case cond {
        input.LessThan(amt) -> intset.subset_greater(acc, amt, True)
        input.GreaterThan(amt) -> intset.subset_less(acc, amt, True)
        _ -> panic
      }
      let ops = back_solve_operation(op, acc)
      let ops = case cond {
        input.LessThan(amt) -> intset.subset_less(ops, amt, False)
        input.GreaterThan(amt) -> intset.subset_greater(ops, amt, False)
        _ -> panic
      }
      intset.set_union(noops, ops)
    }
  }
  next_set
}

pub fn run(input: Input) -> Int {
  let output =
    input
    |> list.fold_right(intset.set_from_int(2026), back_solve_instruction)
  intset.set_size(output)
}

pub fn main() {
  run.run_problem(load_input, run)
}
