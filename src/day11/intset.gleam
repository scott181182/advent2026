import gleam/int
import gleam/list
import gleam/option
import gleam/order
import gleam/string

import day11/range.{type IntRange}

pub type IntSet {
  IntSet(ranges: List(IntRange))
}

pub fn set_to_string(iset: IntSet) -> String {
  "{ " <> list.map(iset.ranges, range.to_string) |> string.join(", ") <> " }"
}

pub fn set_from_int(value: Int) -> IntSet {
  IntSet([range.Singleton(value)])
}

pub fn set_size(int_set: IntSet) -> Int {
  list.map(int_set.ranges, range.size) |> list.fold(0, int.add)
}

pub fn set_add(iset: IntSet, amt: Int) -> IntSet {
  IntSet(list.map(iset.ranges, fn(range) { range.add(range, amt) }))
}

pub fn set_subtract(iset: IntSet, amt: Int) -> IntSet {
  IntSet(list.map(iset.ranges, fn(range) { range.subtract(range, amt) }))
}

pub fn set_subtract_from(iset: IntSet, amt: Int) -> IntSet {
  IntSet(
    iset.ranges
    |> list.map(fn(range) { range.subtract_from(range, amt) })
    |> list.reverse(),
  )
}

/// Return the IntSet less than (and possibly equal to) the given value.
pub fn subset_less(iset: IntSet, value: Int, include_equals: Bool) -> IntSet {
  list.fold_until(iset.ranges, [], fn(acc, range) {
    case range.subset_less(range, value, include_equals) {
      // We've reached a greater set, so no more sets will be less than this value.
      // This is because the ranges are sorted in descending order.
      option.None -> list.Stop(acc)
      // Build in the opposite order, since it's more efficient.
      option.Some(r) -> list.Continue([r, ..acc])
    }
  })
  // Put in the correct order
  |> list.reverse()
  |> IntSet
}

/// Return the IntSet greater than (and possibly equal to) the given value.
pub fn subset_greater(
  iset: IntSet,
  value: Int,
  include_equals: Bool,
) -> IntSet {
  list.fold_until(iset.ranges, [], fn(acc, range) {
    case range.subset_greater(range, value, include_equals) {
      // We haven't reached a greater subset yet, so keep looking.
      option.None -> list.Continue(acc)
      // Build in the opposite order, since it's more efficient.
      option.Some(r) -> list.Continue([r, ..acc])
    }
  })
  // Put in the correct order
  |> list.reverse()
  |> IntSet
}

pub fn set_add_range(iset: IntSet, range: IntRange) -> IntSet {
  let #(res, remaining) =
    // Fold over the tuple containing the output and the aggregated overlapping `range`.
    list.fold(iset.ranges, #([], option.Some(range)), fn(acc, r) {
      let #(res, remaining) = acc
      case remaining {
        // We're done already!
        option.None -> #(list.append(res, [r]), option.None)
        // Okay, let's see how this range compares to the current range.
        option.Some(range) -> {
          case range.compare(r, range), range.distance(r, range) {
            // Adjacent ranges should be unioned together.
            order.Lt, d if d == -1 -> #(res, option.Some(range.union(r, range)))
            order.Gt, d if d == 1 -> #(res, option.Some(range.union(r, range)))
            // Still less than the range we're inserting, so keep going.
            order.Lt, _ -> #(list.append(res, [r]), option.Some(range))
            // Time to insert our range!
            order.Gt, _ -> #(list.append(res, [range, r]), option.None)
            // Overlap! Union it with our to-insert range and keep going until it's time to insert.
            order.Eq, _ -> #(res, option.Some(range.union(r, range)))
          }
        }
      }
    })

  case remaining {
    option.Some(r) -> IntSet(list.append(res, [r]))
    option.None -> IntSet(res)
  }
}

fn first_or(list: List(a), default: b, cb: fn(a) -> b) {
  case list.first(list) {
    Ok(v) -> cb(v)
    Error(_) -> default
  }
}

pub fn set_union_ranges(
  ranges1: List(IntRange),
  ranges2: List(IntRange),
) -> List(IntRange) {
  use r1 <- first_or(ranges1, ranges2)
  use r2 <- first_or(ranges2, ranges1)

  case range.distance(r1, r2) {
    d if d < -1 -> [r1, ..set_union_ranges(list.drop(ranges1, 1), ranges2)]
    d if d > 1 -> [r2, ..set_union_ranges(ranges1, list.drop(ranges2, 1))]
    // Close enough to union.
    _ -> {
      let union = range.union(r1, r2)
      set_union_ranges([union, ..list.drop(ranges1, 1)], list.drop(ranges2, 1))
    }
  }
}

pub fn set_union(iset1: IntSet, iset2: IntSet) -> IntSet {
  set_union_ranges(iset1.ranges, iset2.ranges) |> IntSet
}
