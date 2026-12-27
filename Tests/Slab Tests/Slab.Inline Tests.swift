#if Finite
    import Cardinal
    import Finite
    import Index
    import Ordinal
    import Slab
    import Slab_Inline
    import Tagged
    import Testing

    @Suite
    struct `Slab.Inline Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}

        @Test
        func `Copyable element surface — insert at, peek, update, remove`() throws {
            var slab = Slab<Int>.Inline<4>()
            let startEmpty = slab.isEmpty
            let startFull = slab.isFull()
            #expect(startEmpty)
            #expect(!startFull)

            let i0 = try #require(Index<Int>(0).bounded() as Index<Int>.Bounded<4>?)
            let i1 = try #require(Index<Int>(1).bounded() as Index<Int>.Bounded<4>?)

            try slab.insert(10, at: i0)
            try slab.insert(20, at: i1)
            let two = slab.count
            let occ0 = slab.isOccupied(at: i0)
            let peek0 = slab.peek(at: i0)
            #expect(two == 2)
            #expect(occ0)
            #expect(peek0 == 10)

            let old = try slab.update(at: i1, with: 25)
            let peek1 = slab.peek(at: i1)
            #expect(old == 20)
            #expect(peek1 == 25)

            let removed = try slab.remove(at: i0)
            let occ0after = slab.isOccupied(at: i0)
            let peek0after = slab.peek(at: i0)
            #expect(removed == 10)
            #expect(!occ0after)
            #expect(peek0after == nil)
        }

        @Test
        func `Composed auto-insert returns stable index and fills to capacity`() throws {
            var slab = Slab<Int>.Inline<2>()

            let a: Index<Int>.Bounded<2> = try slab.insert(1)
            let b: Index<Int>.Bounded<2> = try slab.insert(2)
            let full = slab.isFull()
            #expect(a != b)
            #expect(full)

            var overflowed = false
            do throws(Slab<Int>.Inline<2>.Error) {
                _ = try slab.insert(3)
            } catch {
                overflowed = true
            }
            #expect(overflowed)

            slab.removeAll()
            let empty = slab.isEmpty
            #expect(empty)
        }

        @Test
        func `insert at an occupied slot throws and keeps the element`() throws {
            var slab = Slab<Int>.Inline<2>()
            let index: Index<Int>.Bounded<2> = try slab.insert(1)
            #expect(throws: Slab<Int>.Inline<2>.Error.occupied) { try slab.insert(2, at: index) }
            let kept = slab.peek(at: index)
            #expect(kept == 1)
        }

        @Test
        func `remove and update at a vacant slot throw`() throws {
            var slab = Slab<Int>.Inline<2>()
            let index = try #require(Index<Int>(1).bounded() as Index<Int>.Bounded<2>?)
            #expect(throws: Slab<Int>.Inline<2>.Error.vacant) { try slab.remove(at: index) }
            #expect(throws: Slab<Int>.Inline<2>.Error.vacant) { try slab.update(at: index, with: 1) }
        }

        @Test(.timeLimit(.minutes(1)))
        func `Unchecked insert at an occupied slot and removal at a vacant one stop`() async {
            await #expect(processExitsWith: .failure) {
                var slab = Slab<Int>.Inline<2>()
                let index = try #require(Index<Int>(0).bounded() as Index<Int>.Bounded<2>?)
                slab.insert(1, __unchecked: index)
                slab.insert(2, __unchecked: index)
            }
            await #expect(processExitsWith: .failure) {
                var slab = Slab<Int>.Inline<2>()
                let index = try #require(Index<Int>(0).bounded() as Index<Int>.Bounded<2>?)
                _ = slab.remove(__unchecked: index)
            }
        }

        @Test
        func `Unchecked insert and remove fill and vacate only their slot`() throws {
            var slab = Slab<Int>.Inline<4>()
            let i0 = try #require(Index<Int>(0).bounded() as Index<Int>.Bounded<4>?)
            let i2 = try #require(Index<Int>(2).bounded() as Index<Int>.Bounded<4>?)

            slab.insert(10, __unchecked: i0)
            slab.insert(20, __unchecked: i2)
            let removed = slab.remove(__unchecked: i0)
            let first = slab.isOccupied(at: i0)
            let kept = slab.peek(at: i2)
            #expect(removed == 10)
            #expect(!first)
            #expect(kept == 20)
        }

        struct Move: ~Copyable {
            let id: Int
        }

        @Test
        func `Move-only element surface — insert, remove reachable`() throws {
            var slab = Slab<Move>.Inline<4>()
            let i0 = try #require(Index<Move>(0).bounded() as Index<Move>.Bounded<4>?)
            try slab.insert(Move(id: 7), at: i0)
            let occ = slab.isOccupied(at: i0)
            #expect(occ)
            let out = try slab.remove(at: i0)
            #expect(out.id == 7)
        }
    }
#endif
