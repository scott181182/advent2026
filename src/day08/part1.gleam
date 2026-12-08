import gleam/string

import common/run
import day08/input.{type Input, load_input}

// I assume I'll have to do some recursive lookup in part1, but generating the whole source should be good enough for now!
pub fn generate_password_source(
  source: String,
  length: Int,
  step: Int,
) -> String {
  let slice = string.slice(source, step, step + 1)
  let next = source <> string.reverse(slice)

  case string.length(next) >= length {
    True -> next
    False -> generate_password_source(next, length, step + 1)
  }
}

pub fn run(pw_config: Input) -> String {
  let source =
    generate_password_source(
      pw_config.seed,
      pw_config.start + pw_config.length,
      0,
    )

  string.slice(source, pw_config.start - 1, pw_config.length)
}

pub fn main() {
  run.run_problem(load_input, run)
}
