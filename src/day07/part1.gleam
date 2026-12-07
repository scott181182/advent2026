import gleam/dict.{type Dict}
import gleam/list
import gleam/result.{try}

import snag.{type Result}
import vec/vec2.{Vec2}
import vec/vec2i.{type Vec2i}

import common/run
import day07/input.{type Input, type Position, load_input}

fn solve_position(
  instr_map: Dict(String, Position),
  location: String,
) -> Result(Vec2i) {
  case dict.get(instr_map, location) {
    Error(_) -> snag.error("Unknown location: " <> location)
    Ok(input.Absolute(c)) -> Ok(c)
    Ok(input.Relative(other, offset)) -> {
      use other_pos <- try(solve_position(instr_map, other))
      Ok(vec2i.add(other_pos, offset))
    }
    Ok(input.Between(a, b)) -> {
      use a_pos <- try(solve_position(instr_map, a))
      use b_pos <- try(solve_position(instr_map, b))
      vec2i.add(a_pos, b_pos)
      |> vec2i.divide(Vec2(2, 2))
      |> snag.replace_error("Cannot compute midpoint of " <> a <> " and " <> b)
    }
  }
}

pub fn run(instructions: Input) -> Result(Vec2i) {
  let instr_map =
    instructions
    |> list.map(fn(inst) { #(inst.location, inst.position) })
    |> dict.from_list()

  solve_position(instr_map, "SHOVEL")
}

pub fn main() {
  run.run_problem(load_input, run)
}
