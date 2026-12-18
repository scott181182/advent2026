import gleam/dict.{type Dict}
import gleam/list
import gleam/result.{try}
import gleam/string

import snag.{type Result}

import common/grid.{type Grid}

pub type Tile {
  Wall
  Empty
}

pub type Room {
  Room(name: String, recursive: Grid(String), mundane: Grid(Tile))
}

pub type Input =
  Dict(String, Room)

fn parse_tile(char: String) -> Result(Tile) {
  case char {
    "." -> Ok(Empty)
    "#" -> Ok(Wall)
    _ -> snag.error("Unknown tile")
  }
}

fn parse_room_line(line: String) -> Result(List(Tile)) {
  line
  |> string.to_graphemes()
  |> list.map(parse_tile)
  |> result.all()
}

fn parse_mundane_room_grid(region: String) -> Result(Grid(Tile)) {
  region
  |> string.split("\n")
  |> list.map(parse_room_line)
  |> result.all()
  |> result.map(grid.from_list)
}

fn parse_recursive_room_grid(region: String) -> Grid(String) {
  region
  |> string.split("\n")
  |> list.map(fn(line) { string.to_graphemes(line) })
  |> grid.from_list()
}

fn parse_room_name(line: String) -> Result(String) {
  case string.split(line, "\"") {
    [_, name, _] -> Ok(name)
    _ -> snag.error("Invalid room name format: " <> line)
  }
}

fn parse_room(data: String) -> Result(Room) {
  case string.split(data, "\n\n") {
    [room_line, rec, mun] -> {
      use room <- try(parse_room_name(room_line))
      let recursive = parse_recursive_room_grid(rec)
      use mundane <- try(parse_mundane_room_grid(mun))
      Ok(Room(room, recursive, mundane))
    }
    _ -> snag.error("Invalid room format")
  }
}

pub fn load_input(input: String) -> Result(Input) {
  string.split(input, "\n\n\n")
  |> list.map(fn(data) {
    use room <- try(parse_room(data))
    Ok(#(room.name, room))
  })
  |> result.all()
  |> result.map(dict.from_list)
}
