import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/result

fn accumulate_counts(counts: Dict(Int, Int), line: Int) -> Dict(Int, Int) {
  let count = dict.get(counts, line) |> result.unwrap(0)
  dict.insert(counts, line, count + 1)
}

pub fn get_counts(input: List(Int)) -> List(#(Int, Int)) {
  list.fold(input, dict.new(), accumulate_counts)
  |> dict.to_list()
  |> list.sort(fn(t1, t2) { int.compare(t2.1, t1.1) })
}

pub fn multiply_first_3(input: List(#(Int, Int))) -> Int {
  input
  |> list.take(3)
  |> list.map(fn(t) { t.0 })
  |> list.fold(1, int.multiply)
}
