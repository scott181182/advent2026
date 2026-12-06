import gleam/int
import gleam/list
import gleam/result.{try}
import gleam/string

import snag.{type Result}

pub type Button {
  Append(Int)
  Multiply(Int)
  Divide(Int)
  Assign(Int, Int)
  Octal
  Backspace
}

fn parse_trailing_number(text: String) -> Result(Int) {
  text
  // Drop the trailing "]".
  |> string.drop_end(1)
  |> int.parse()
  |> snag.replace_error("Invalid number: " <> text)
}

fn parse_assign(rest: String) -> Result(Button) {
  case string.split(rest, "->") {
    [lhs, rhs] -> {
      use lhs <- try(
        int.parse(lhs) |> snag.replace_error("Invalid number: " <> lhs),
      )
      use rhs <- try(parse_trailing_number(rhs))
      Ok(Assign(lhs, rhs))
    }
    _ -> snag.error("Invalid assignment: " <> rest)
  }
}

fn parse_button(btn_text: String) -> Result(Button) {
  case btn_text {
    "[oct]" -> Ok(Octal)
    "[bksp]" -> Ok(Backspace)
    "[*" <> rest -> {
      parse_trailing_number(rest) |> result.map(Multiply)
    }
    "[/" <> rest -> {
      parse_trailing_number(rest) |> result.map(Divide)
    }
    "[" <> rest ->
      case string.contains(rest, "->") {
        True -> parse_assign(rest)
        False -> parse_trailing_number(rest) |> result.map(Append)
      }
    _ -> snag.error("Invalid button: " <> btn_text)
  }
}

pub type Input =
  List(Button)

pub fn load_input(data: String) -> Result(Input) {
  data
  |> string.split(" ")
  |> list.map(parse_button)
  |> result.all
}
