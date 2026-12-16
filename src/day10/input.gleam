import gleam/list
import gleam/result
import gleam/string

import snag.{type Result}

import common/grid.{type Grid}

pub type Tile {
  Path
  Crystal
  Shelter
  Robot
}

pub type Region =
  Grid(Tile)

pub type Input =
  List(Region)

pub fn tile_to_string(tile: Tile) -> String {
  case tile {
    Path -> "."
    Crystal -> "#"
    Shelter -> "S"
    Robot -> "@"
  }
}

fn parse_tile(char: String) -> Result(Tile) {
  case char {
    "." -> Ok(Path)
    "#" -> Ok(Crystal)
    "S" -> Ok(Shelter)
    "@" -> Ok(Robot)
    _ -> snag.error("Unknown tile")
  }
}

fn parse_line(line: String) -> Result(List(Tile)) {
  line
  |> string.to_graphemes()
  |> list.map(parse_tile)
  |> result.all()
}

fn parse_region(region: String) -> Result(Region) {
  region
  |> string.split("\n")
  |> list.map(parse_line)
  |> result.all()
  |> result.map(grid.from_list)
}

pub fn load_input(input: String) -> Result(Input) {
  string.split(input, "\n\n")
  |> list.map(parse_region)
  |> result.all()
}
