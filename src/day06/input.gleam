import gleam/int
import gleam/list
import gleam/result.{try}
import gleam/string

import snag.{type Result}

pub type Connection {
  Connection(src: Int, dst: List(Int))
}

fn parse_line(line: String) -> Result(Connection) {
  case string.split(line, "-") {
    [src, dst] -> {
      use src <- try(
        int.parse(src) |> snag.replace_error("Invalid source: " <> src),
      )
      use dst <- try(
        string.split(dst, ",")
        |> list.map(int.parse)
        |> result.all
        |> snag.replace_error("Invalid destination: " <> dst),
      )
      Ok(Connection(src, dst))
    }
    _ -> snag.error("Invalid line: " <> line)
  }
}

pub type Input =
  List(Connection)

pub fn load_input(data: String) -> Result(Input) {
  data
  |> string.split("\n")
  |> list.map(parse_line)
  |> result.all
}
