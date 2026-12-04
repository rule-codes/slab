# slab

Use this package when you need a fixed-capacity container of `~Copyable` or Copyable elements that hands out an index on insertion and keeps every element at that index until it is removed, such as a table of live handles, connections or tasks addressed by slot. Start from `Slab<E>`, whose storage is heap-allocated, or from `Slab<E>.Inline<n>` (in `Slab Inline`, with the trait `Finite`) when the capacity is a compile-time constant and the storage should live inline, addressed by `Index<E>.Bounded<n>`. Both are spellings of `__Slab`; use the `Buffer Slab` library of swift-buffer-slab directly only when you need the raw occupancy-bitmap column that `__Slab` wraps, without its checked operations.

## Laws

- An index is stable: removing, updating or inserting at other slots never moves an element or changes the index that reaches it.
- Indices are not generational. After a slot is removed, inserting without an index fills the first vacant slot, which can be that same slot, so an old index then reaches the new element.
- Capacity is fixed when the slab is created and is at least `minimumCapacity`; a slab never grows. Inserting without an index when no slot is vacant fails with `.full`, and `vacancy()` returns `nil`.
- Inserting at an occupied slot fails with `.occupied` and leaves the slot's element in place. Removing or updating a vacant slot fails with `.vacant`. `peek(at:)` on a vacant slot returns `nil` instead of failing.
- `update(at:with:)` swaps in the new element and returns the old one; the slot stays occupied and the count does not change.
- `count` and `occupancy` are the same value: the number of occupied slots.
- The `__unchecked` variants of `insert` and `remove` do not check the slot's occupancy. The caller guarantees the slot is vacant for an insert and occupied for a remove.
- `removeAll()` destroys every element. `drain(_:)` removes every element and hands each one to the closure; both leave the slab empty. `drain(_:)` promises no order.
- Destroying a `Slab<E>.Inline<n>` destroys every element still in it.
