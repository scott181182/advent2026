import gleam/erlang/process
import gleam/int
import gleam/list
import gleam/result.{try}

import snag.{type Result}

pub fn ok(cb: fn(a) -> b) -> fn(a) -> Result(b) {
  fn(value) { Ok(cb(value)) }
}

/// Maps a list to a list of tuples containing each element and its index.
pub fn enumerate(list: List(a)) -> List(#(a, Int)) {
  list
  |> list.index_map(fn(value, i) { #(value, i) })
}

pub fn range(start: Int, stop: Int) -> List(Int) {
  int.range(stop - 1, start - 1, [], list.prepend)
}

pub fn swap(value: List(a), i: Int, j: Int) -> List(a) {
  assert i >= 0
  assert j < list.length(value)
  assert i < j

  let a = list.drop(value, i) |> list.first()
  let b = list.drop(value, j) |> list.first()
  case a, b {
    Ok(a), Ok(b) ->
      list.index_map(value, fn(item, idx) {
        case idx {
          x if x == i -> b
          x if x == j -> a
          _ -> item
        }
      })
    _, _ -> value
  }
}

pub fn parallel_fold(
  list: List(a),
  initial: result,
  process_fn: fn(a) -> b,
  fold_fn: fn(result, b) -> result,
  timeout: Int,
) -> Result(result) {
  let subject = process.new_subject()

  // Spawn a process for every cell that _could_ have squares
  let pids =
    list.fold(list, [], fn(pids, value) {
      [
        process.spawn(fn() {
          let mapped = process_fn(value)
          process.send(subject, mapped)
        }),
        ..pids
      ]
    })

  list.try_fold(pids, initial, fn(acc, _pid) {
    use mapped <- try(
      process.receive(subject, timeout)
      |> snag.replace_error("Failed to receive result"),
    )
    Ok(fold_fn(acc, mapped))
  })
}
