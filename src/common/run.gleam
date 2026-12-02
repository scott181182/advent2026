import gleam/int
import gleam/io
import gleam/list
import gleam/result.{try}

import argv
import snag.{type Result}

import common/input.{load_input_file}

pub fn run_problem_on_string(
  data: String,
  input_fn: fn(String) -> Result(input),
  run_fn: fn(input) -> Int,
) -> Result(Int) {
  use input <- try(
    input_fn(data)
    |> snag.context("Failed to parse input"),
  )
  Ok(run_fn(input))
}

pub fn run_problem_on_file(
  filename: String,
  input_fn: fn(String) -> Result(input),
  run_fn: fn(input) -> Int,
) -> Result(Int) {
  use filedata <- try(load_input_file(filename))
  run_problem_on_string(filedata, input_fn, run_fn)
}

fn run_inner(
  input_fn: fn(String) -> Result(input),
  run_fn: fn(input) -> Int,
) -> Result(Int) {
  let args = argv.load().arguments
  use filename <- try(
    list.first(args)
    |> snag.replace_error("Expected filename argument"),
  )
  run_problem_on_file(filename, input_fn, run_fn)
}

pub fn run_problem(
  input_fn: fn(String) -> Result(input),
  run_fn: fn(input) -> Int,
) -> Nil {
  case run_inner(input_fn, run_fn) {
    Ok(i) -> io.println("Result: " <> int.to_string(i))
    Error(e) -> io.println_error(snag.pretty_print(e))
  }
}
