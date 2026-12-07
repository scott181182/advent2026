import gleam/int
import gleam/list
import gleam/result.{try}
import gleam/string

import snag.{type Result}
import vec/vec2.{Vec2}
import vec/vec2i.{type Vec2i}

pub type Position {
  Absolute(Vec2i)
  Relative(String, Vec2i)
  Between(String, String)
}

pub type Instruction {
  Instruction(location: String, position: Position)
}

fn parse_coord(coord: String) -> Result(Vec2i) {
  case string.split(coord, ",") {
    [x_str, y_str] -> {
      use x <- try(
        int.parse(x_str)
        |> snag.replace_error("Invalid x coordinate: " <> x_str),
      )
      use y <- try(
        int.parse(y_str)
        |> snag.replace_error("Invalid y coordinate: " <> y_str),
      )
      Ok(Vec2(x, y))
    }
    _ -> snag.error("Invalid coordinate: " <> coord)
  }
}

fn parse_instruction(line: String) -> Result(Instruction) {
  let parts = string.split(line, " ")

  case parts {
    [name, "is", "at", coord] -> {
      use coord <- try(parse_coord(coord))
      Ok(Instruction(name, Absolute(coord)))
    }
    [name, "is", offset, "from", other] -> {
      // This should be able to parse the offset syntax (with preceding '+' or '-').
      use coord <- try(parse_coord(offset))
      Ok(Instruction(name, Relative(other, coord)))
    }
    [name, "is", "between", a, "and", b] -> {
      Ok(Instruction(name, Between(a, b)))
    }
    _ -> snag.error("Invalid instruction: " <> line)
  }
}

pub type Input =
  List(Instruction)

pub fn load_input(data: String) -> Result(Input) {
  data
  |> string.split("\n")
  |> list.map(parse_instruction)
  |> result.all
}
