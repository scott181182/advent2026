import gleam/result.{try}

import simplifile
import snag.{type Result}

pub fn load_input_file(filename: String) -> Result(String) {
  use filedata <- try(
    simplifile.read(filename)
    |> result.map_error(simplifile.describe_error)
    |> result.map_error(snag.new),
  )
  Ok(filedata)
}
