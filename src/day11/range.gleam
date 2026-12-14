import gleam/int
import gleam/option.{type Option}
import gleam/order

pub type IntRange {
  Singleton(Int)
  Range(min: Int, max: Int)
}

pub fn to_string(range: IntRange) -> String {
  case range {
    Singleton(value) -> int.to_string(value)
    Range(min, max) ->
      "[" <> int.to_string(min) <> "-" <> int.to_string(max) <> ")"
  }
}

pub fn size(range: IntRange) -> Int {
  case range {
    Singleton(_) -> 1
    Range(min, max) -> max - min
  }
}

pub fn contains(range: IntRange, value: Int) -> Bool {
  case range {
    Singleton(v) -> v == value
    Range(min, max) -> min <= value && value < max
  }
}

pub fn overlaps(range1: IntRange, range2: IntRange) -> Bool {
  case range1, range2 {
    Singleton(v1), Singleton(v2) -> v1 == v2
    Singleton(v), Range(min, max) -> min <= v && v < max
    Range(min, max), Singleton(v) -> min <= v && v < max
    Range(min1, max1), Range(min2, max2) -> min1 < max2 && min2 < max1
  }
}

pub fn compare(range1: IntRange, range2: IntRange) -> order.Order {
  case range1, range2 {
    Singleton(v1), Singleton(v2) -> int.compare(v1, v2)
    Singleton(v), Range(min, _) if v < min -> order.Lt
    Singleton(v), Range(_, max) if v >= max -> order.Gt
    Singleton(_), Range(_, _) -> order.Eq
    Range(min, _), Singleton(v) if v < min -> order.Gt
    Range(_, max), Singleton(v) if v >= max -> order.Lt
    Range(_, _), Singleton(_) -> order.Eq
    Range(_, max1), Range(min2, _) if max1 < min2 -> order.Lt
    Range(min1, _), Range(_, max2) if min1 > max2 -> order.Gt
    Range(_, _), Range(_, _) -> order.Eq
  }
}

pub fn distance(range1: IntRange, range2: IntRange) -> Int {
  case compare(range1, range2), range1, range2 {
    order.Eq, _, _ -> 0
    _, Singleton(v1), Singleton(v2) -> v1 - v2

    // Less Than should result in negative distances.
    order.Lt, Singleton(v), Range(min, _) -> v - min
    order.Lt, Range(_, max), Singleton(v) -> max - v - 1
    order.Lt, Range(_, max1), Range(min2, _) -> max1 - min2 - 1

    // Greater Than should result in positive distances.
    order.Gt, Singleton(v), Range(_, max) -> v - max + 1
    order.Gt, Range(min, _), Singleton(v) -> min - v
    order.Gt, Range(min1, _), Range(_, max2) -> min1 - max2 + 1
  }
}

pub fn add(range: IntRange, amt: Int) -> IntRange {
  case range {
    Singleton(value) -> Singleton(value + amt)
    Range(min, max) -> Range(min + amt, max + amt)
  }
}

pub fn subtract(range: IntRange, amt: Int) -> IntRange {
  case range {
    Singleton(value) -> Singleton(value - amt)
    Range(min, max) -> Range(min - amt, max - amt)
  }
}

pub fn subtract_from(range: IntRange, amt: Int) -> IntRange {
  case range {
    Singleton(value) -> Singleton(amt - value)
    Range(min, max) -> Range(amt - { max - 1 }, amt - { min - 1 })
  }
}

/// Assumes the ranges overlap or are adjacent.
pub fn union(range1: IntRange, range2: IntRange) -> IntRange {
  case range1, range2 {
    Singleton(v1), Singleton(v2) if v1 == v2 -> Singleton(v1)
    Singleton(v1), Singleton(v2) -> Range(int.min(v1, v2), int.max(v1, v2) + 1)
    Singleton(v), Range(min, max) -> Range(int.min(v, min), int.max(v, max))
    Range(min, max), Singleton(v) -> Range(int.min(v, min), int.max(v, max))
    Range(min1, max1), Range(min2, max2) ->
      Range(int.min(min1, min2), int.max(max1, max2))
  }
}

pub fn subset_less(
  range: IntRange,
  value: Int,
  include_equals: Bool,
) -> Option(IntRange) {
  case include_equals, range {
    False, Singleton(v) if v < value -> option.Some(Singleton(v))
    True, Singleton(v) if v <= value -> option.Some(Singleton(v))
    _, Singleton(_) -> option.None

    _, Range(_, max) if max <= value -> option.Some(range)
    False, Range(min, _) if min >= value -> option.None
    True, Range(min, _) if min > value -> option.None
    // Overlap!
    // Do we reduce to singleton?
    False, Range(min, _) if min == value - 1 -> option.Some(Singleton(min))
    True, Range(min, _) if min == value -> option.Some(Singleton(min))
    // Non-singleton overlap.
    False, Range(min, _) -> option.Some(Range(min, value))
    True, Range(min, _) -> option.Some(Range(min, value + 1))
  }
}

pub fn subset_greater(
  range: IntRange,
  value: Int,
  include_equals: Bool,
) -> Option(IntRange) {
  case include_equals, range {
    False, Singleton(v) if v > value -> option.Some(Singleton(v))
    True, Singleton(v) if v >= value -> option.Some(Singleton(v))
    _, Singleton(_) -> option.None

    _, Range(_, max) if max <= value -> option.None
    False, Range(_, max) if max - 1 == value -> option.None
    False, Range(min, _) if min > value -> option.Some(range)
    True, Range(min, _) if min >= value -> option.Some(range)
    // Overlap!
    // Do we reduce to singleton?
    False, Range(_, max) if max - 2 == value -> option.Some(Singleton(max - 1))
    True, Range(_, max) if max - 1 == value -> option.Some(Singleton(max - 1))
    // Non-singleton overlap.
    False, Range(_, max) -> option.Some(Range(value + 1, max))
    True, Range(_, max) -> option.Some(Range(value, max))
  }
}
