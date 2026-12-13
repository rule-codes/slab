#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Slab
    import Slab_Inline
    import Testing

    extension Allocations {
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let inlineSlot: Index<Swift.Int>.Bounded<4> = Index<Swift.Int>(1).bounded()!
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let inlineSpare: Index<Swift.Int>.Bounded<4> = Index<Swift.Int>(3).bounded()!
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let inlineElement: Swift.Int = 7

        static func inlineFilled() -> Slab<Swift.Int>.Inline<4> {
            var slab = Slab<Swift.Int>.Inline<4>()
            slab.insert(5, __unchecked: Self.inlineSlot)
            return slab
        }

        @Test
        func `__Slab.init() inline by hand`() {
            Self.record("__Slab.init()", expected: 0) {
                Benchmark.consume(Slab<Swift.Int>.Inline<4>().isEmpty)
            }
        }

        @Test
        func `__Slab.isFull() inline by hand`() {
            let slab = Self.inlineFilled()
            Self.record("__Slab.isFull()", expected: 0) {
                Benchmark.consume(slab.isFull())
            }
        }

        @Test
        func `__Slab.isOccupied(at:) inline by hand`() {
            let slab = Self.inlineFilled()
            Self.record("__Slab.isOccupied(at:)", expected: 0) {
                Benchmark.consume(slab.isOccupied(at: Self.inlineSlot))
            }
        }

        @Test
        func `__Slab.vacancy() inline by hand`() {
            let slab = Self.inlineFilled()
            Self.record("__Slab.vacancy()", expected: 0) {
                Benchmark.consume(slab.vacancy())
            }
        }

        @Test
        func `__Slab.peek(at:) inline by hand`() {
            let slab = Self.inlineFilled()
            Self.record("__Slab.peek(at:)", expected: 0) {
                Benchmark.consume(slab.peek(at: Self.inlineSlot))
            }
        }

        @Test
        func `__Slab.insert(_:) inline by hand`() {
            var slab = Self.inlineFilled()
            Self.record("__Slab.insert(_:)", expected: 0) {
                do {
                    let index: Index<Swift.Int>.Bounded<4> = try slab.insert(Self.inlineElement)
                    Benchmark.consume(slab.remove(__unchecked: index))
                } catch {}
            }
        }

        @Test
        func `__Slab.insert(_:at:) inline by hand`() {
            var slab = Self.inlineFilled()
            Self.record("__Slab.insert(_:at:)", expected: 0) {
                do { try slab.insert(Self.inlineElement, at: Self.inlineSpare) } catch {}
                Benchmark.consume(slab.remove(__unchecked: Self.inlineSpare))
            }
        }

        @Test
        func `__Slab.insert(_:__unchecked:) inline by hand`() {
            var slab = Self.inlineFilled()
            Self.record("__Slab.insert(_:__unchecked:)", expected: 0) {
                slab.insert(Self.inlineElement, __unchecked: Self.inlineSpare)
                Benchmark.consume(slab.remove(__unchecked: Self.inlineSpare))
            }
        }

        @Test
        func `__Slab.remove(at:) inline by hand`() {
            var slab = Self.inlineFilled()
            Self.record("__Slab.remove(at:)", expected: 0) {
                slab.insert(Self.inlineElement, __unchecked: Self.inlineSpare)
                do { Benchmark.consume(try slab.remove(at: Self.inlineSpare)) } catch {}
            }
        }

        @Test
        func `__Slab.remove(__unchecked:) inline by hand`() {
            var slab = Self.inlineFilled()
            Self.record("__Slab.remove(__unchecked:)", expected: 0) {
                slab.insert(Self.inlineElement, __unchecked: Self.inlineSpare)
                Benchmark.consume(slab.remove(__unchecked: Self.inlineSpare))
            }
        }

        @Test
        func `__Slab.update(at:with:) inline by hand`() {
            var slab = Self.inlineFilled()
            Self.record("__Slab.update(at:with:)", expected: 0) {
                do { Benchmark.consume(try slab.update(at: Self.inlineSlot, with: Self.inlineElement)) } catch {}
            }
        }

        @Test
        func `__Slab.removeAll() inline by hand`() {
            var slab = Self.inlineFilled()
            Self.record("__Slab.removeAll()", expected: 0) {
                slab.insert(Self.inlineElement, __unchecked: Self.inlineSpare)
                slab.removeAll()
                Benchmark.consume(slab.isFull())
            }
        }
    }
#endif
