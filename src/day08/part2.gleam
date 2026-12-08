import gleam/bool
import gleam/float
import gleam/int
import gleam/result
import gleam/string

import common/run
import day08/input.{type Input, load_input}

/// Determine which previous step would have generated the character at the given index in the password source.
fn get_step_for_index(seed_length: Int, index: Int) -> Int {
  // The length of the password source after applying a given step `n` on a seed of length `s`:
  //     length = s + n(n+1)/2
  let a = 0.5
  let b = 0.5
  let c = { seed_length - index } |> int.to_float
  let radical = float.square_root(b *. b -. 4.0 *. a *. c) |> result.unwrap(0.0)
  let x = { radical -. b } /. { 2.0 *. a }

  float.truncate(x)
}

fn get_password_character(seed: String, index: Int) -> String {
  let seed_length = string.length(seed)
  use <- bool.lazy_guard(index < seed_length, return: fn() {
    string.slice(seed, index, 1)
  })

  let prev_step = get_step_for_index(seed_length, index)
  let step_start_index = seed_length + prev_step * { prev_step + 1 } / 2

  let step_size = prev_step
  let delta = index - step_start_index
  let prev_index = prev_step + step_size - delta
  get_password_character(seed, prev_index)
}

pub fn get_password_string(seed: String, start: Int, length: Int) -> String {
  use ret, idx <- int.range(start, start + length, "")

  ret <> get_password_character(seed, idx)
}

pub fn run(pw_config: Input) -> String {
  get_password_string(
    pw_config.seed,
    pw_config.start - 1 + 100_000_000_000_000,
    pw_config.length,
  )
}

pub fn main() {
  run.run_problem(load_input, run)
}
