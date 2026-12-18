/// A layer over gleamy/priority_queue providing for deduplication.
import gleam/dict.{type Dict}
import gleam/float
import gleam/result.{try}

import gleamy/priority_queue.{type Queue as PQ}

pub opaque type Queue(a) {
  Queue(queue: PQ(#(a, Float)), priorties: Dict(a, Float))
}

/// Creates a new empty priority queue with the provided comparison function.
pub fn new() -> Queue(a) {
  Queue(
    priority_queue.new(fn(a, b) {
      let #(_, pa) = a
      let #(_, pb) = b
      float.compare(pa, pb)
    }),
    dict.new(),
  )
}

/// Removes and returns the minimum element from the priority queue,
/// along with the new queue.
pub fn pop(from queue: Queue(a)) -> Result(#(a, Queue(a)), Nil) {
  use #(#(result, p), new_queue) <- try(priority_queue.pop(queue.queue))
  case dict.get(queue.priorties, result) {
    // See if priority matches current priority in the dictionary
    Ok(current_priority) if p == current_priority -> {
      Ok(#(result, Queue(new_queue, dict.delete(queue.priorties, result))))
    }
    _ -> pop(Queue(new_queue, queue.priorties))
  }
}

/// Returns the minimum element in the priority queue without removing it.
pub fn peek(from queue: Queue(a)) -> Result(a, Nil) {
  priority_queue.peek(queue.queue) |> result.map(fn(tup) { tup.0 })
}

/// Inserts a new element into the priority queue.
pub fn push(
  onto queue: Queue(a),
  this item: a,
  with priority: Float,
) -> Queue(a) {
  Queue(
    priority_queue.push(queue.queue, #(item, priority)),
    dict.insert(queue.priorties, item, priority),
  )
}

/// Checks whether the priority queue is empty or not.
pub fn is_empty(queue: Queue(a)) -> Bool {
  priority_queue.is_empty(queue.queue)
}

/// Returns the number of elements in the priority queue.
pub fn count(queue: Queue(a)) -> Int {
  dict.size(queue.priorties)
}

pub fn has_item(queue: Queue(a), item: a) -> Bool {
  dict.has_key(queue.priorties, item)
}
