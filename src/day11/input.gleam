import gleam/bool
import gleam/int
import gleam/list
import gleam/result.{try}
import gleam/string

import snag.{type Result}

pub type Condition {
  Always
  LessThan(Int)
  GreaterThan(Int)
}

pub type Operation {
  Add(Int)
  Subtract(Int)
}

pub type Instruction {
  Instruction(op: Operation, cond: Condition)
}

pub type Input =
  List(Instruction)

fn parse_condition(rest: String) -> Result(Condition) {
  let rest = string.trim_start(rest)
  use <- bool.guard(string.is_empty(rest), Ok(Always))

  case rest {
    "if acc < " <> amt -> {
      use amt <- try(
        int.parse(amt)
        |> snag.replace_error("Invalid number in condition: " <> amt),
      )
      Ok(LessThan(amt))
    }
    "if acc > " <> amt -> {
      use amt <- try(
        int.parse(amt)
        |> snag.replace_error("Invalid number in condition: " <> amt),
      )
      Ok(GreaterThan(amt))
    }
    _ -> snag.error("Invalid condition: " <> rest)
  }
}

fn parse_add_instruction(rest: String) -> Result(Instruction) {
  case string.split_once(rest, " ") {
    Ok(#(amt, cond_str)) -> {
      use amt <- try(
        int.parse(amt)
        |> snag.replace_error("Invalid number in instruction: " <> amt),
      )
      use cond <- try(
        parse_condition(cond_str)
        |> snag.replace_error("Invalid condition in instruction: " <> cond_str),
      )
      Ok(Instruction(Add(amt), cond))
    }
    Error(_) -> {
      use amt <- try(
        int.parse(rest)
        |> snag.replace_error("Invalid number in instruction: " <> rest),
      )
      Ok(Instruction(Add(amt), Always))
    }
  }
}

fn parse_subtract_instruction(rest: String) -> Result(Instruction) {
  case string.split_once(rest, " ") {
    Ok(#(amt, "- acc" <> cond_str)) -> {
      use amt <- try(
        int.parse(amt)
        |> snag.replace_error("Invalid number in instruction: " <> amt),
      )
      use cond <- try(
        parse_condition(cond_str)
        |> snag.replace_error("Invalid condition in instruction: " <> cond_str),
      )
      Ok(Instruction(Subtract(amt), cond))
    }
    Ok(_) -> snag.error("Invalid instruction: " <> rest)
    Error(_) -> snag.error("Invalid instruction: " <> rest)
  }
}

fn parse_instruction(line: String) -> Result(Instruction) {
  case line {
    "acc = acc + " <> rest -> parse_add_instruction(rest)
    "acc = " <> rest -> parse_subtract_instruction(rest)
    _ -> snag.error("Invalid instruction: " <> line)
  }
}

pub fn load_input(data: String) -> Result(Input) {
  data
  |> string.split("\n")
  |> list.map(parse_instruction)
  |> result.all()
}
