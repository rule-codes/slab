#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Slab
    import Testing

    extension Allocations {
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let slot = Index<Swift.Int>(1)
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let element: Swift.Int = 7

        static func filled() -> Slab<Swift.Int> {
            var slab = Slab<Swift.Int>(minimumCapacity: 8)
            do { try slab.insert(3, at: Index<Swift.Int>(0)) } catch {}
            do { try slab.insert(5, at: Self.slot) } catch {}
            return slab
        }

        @Test
        func `__Slab.init() by hand`() {
            Self.record("__Slab.init()", expected: 1) {
                Benchmark.consume(Slab<Swift.Int>().isEmpty)
            }
        }

        @Test
        func `__Slab.init(minimumCapacity:) by hand`() {
            Self.record("__Slab.init(minimumCapacity:)", expected: 2) {
                Benchmark.consume(Slab<Swift.Int>(minimumCapacity: 8).isEmpty)
            }
        }

        @Test
        func `__Slab.take() by hand`() {
            Self.record("__Slab.take()", expected: 1) {
                Benchmark.consume(Slab<Swift.Int>().take().isEmpty)
            }
        }

        @Test
        func `__Slab.count by hand`() {
            let slab = Self.filled()
            Self.record("__Slab.count", expected: 0) {
                Benchmark.consume(slab.count)
            }
        }

        @Test
        func `__Slab.occupancy by hand`() {
            let slab = Self.filled()
            Self.record("__Slab.occupancy", expected: 0) {
                Benchmark.consume(slab.occupancy)
            }
        }

        @Test
        func `__Slab.isEmpty by hand`() {
            let slab = Self.filled()
            Self.record("__Slab.isEmpty", expected: 0) {
                Benchmark.consume(slab.isEmpty)
            }
        }

        @Test
        func `__Slab.isFull() by hand`() {
            let slab = Self.filled()
            Self.record("__Slab.isFull()", expected: 0) {
                Benchmark.consume(slab.isFull())
            }
        }

        @Test
        func `__Slab.isOccupied(at:) by hand`() {
            let slab = Self.filled()
            Self.record("__Slab.isOccupied(at:)", expected: 0) {
                Benchmark.consume(slab.isOccupied(at: Self.slot))
            }
        }

        @Test
        func `__Slab.vacancy() by hand`() {
            let slab = Self.filled()
            Self.record("__Slab.vacancy()", expected: 0) {
                Benchmark.consume(slab.vacancy())
            }
        }

        @Test
        func `__Slab.peek(at:) by hand`() {
            let slab = Self.filled()
            Self.record("__Slab.peek(at:)", expected: 0) {
                Benchmark.consume(slab.peek(at: Self.slot))
            }
        }

        @Test
        func `__Slab.insert(_:) by hand`() {
            var slab = Self.filled()
            Self.record("__Slab.insert(_:)", expected: 0) {
                do {
                    let index = try slab.insert(Self.element)
                    Benchmark.consume(slab.remove(__unchecked: index))
                } catch {}
            }
        }

        @Test
        func `__Slab.insert(_:at:) by hand`() {
            var slab = Self.filled()
            let index = Index<Swift.Int>(4)
            Self.record("__Slab.insert(_:at:)", expected: 0) {
                do { try slab.insert(Self.element, at: index) } catch {}
                Benchmark.consume(slab.remove(__unchecked: index))
            }
        }

        @Test
        func `__Slab.insert(_:__unchecked:) by hand`() {
            var slab = Self.filled()
            let index = Index<Swift.Int>(4)
            Self.record("__Slab.insert(_:__unchecked:)", expected: 0) {
                slab.insert(Self.element, __unchecked: index)
                Benchmark.consume(slab.remove(__unchecked: index))
            }
        }

        @Test
        func `__Slab.remove(at:) by hand`() {
            var slab = Self.filled()
            let index = Index<Swift.Int>(4)
            Self.record("__Slab.remove(at:)", expected: 0) {
                slab.insert(Self.element, __unchecked: index)
                do { Benchmark.consume(try slab.remove(at: index)) } catch {}
            }
        }

        @Test
        func `__Slab.remove(__unchecked:) by hand`() {
            var slab = Self.filled()
            let index = Index<Swift.Int>(4)
            Self.record("__Slab.remove(__unchecked:)", expected: 0) {
                slab.insert(Self.element, __unchecked: index)
                Benchmark.consume(slab.remove(__unchecked: index))
            }
        }

        @Test
        func `__Slab.update(at:with:) by hand`() {
            var slab = Self.filled()
            Self.record("__Slab.update(at:with:)", expected: 0) {
                do { Benchmark.consume(try slab.update(at: Self.slot, with: Self.element)) } catch {}
            }
        }

        @Test
        func `__Slab.removeAll() by hand`() {
            var slab = Self.filled()
            Self.record("__Slab.removeAll()", expected: 3) {
                slab.insert(Self.element, __unchecked: Index<Swift.Int>(4))
                slab.removeAll()
                Benchmark.consume(slab.isEmpty)
            }
        }

        @Test
        func `__Slab.drain(_:) by hand`() {
            var slab = Self.filled()
            Self.record("__Slab.drain(_:)", expected: 3) {
                slab.insert(Self.element, __unchecked: Index<Swift.Int>(4))
                slab.drain { Benchmark.consume($0) }
                Benchmark.consume(slab.isEmpty)
            }
        }
    }
#endif
