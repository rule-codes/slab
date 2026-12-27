import Cardinal
import Finite
import Index
import Ordinal
import Slab
import Slab_Inline
import Storage
import Tagged
import Testing

@Suite
struct `Slab Tests` {
    @Suite struct Unit {}
    @Suite struct `Edge Case` {}
    @Suite struct Integration {}

    @Test
    func `init creates empty slab`() {
        let slab = Slab<Int>()
        let empty = slab.isEmpty
        let occ = slab.occupancy
        #expect(empty == true)
        #expect(occ == .zero)
    }

    @Test
    func `init with minimum capacity`() {
        let slab = Slab<Int>(minimumCapacity: 10)
        let empty = slab.isEmpty
        let occ = slab.occupancy
        #expect(empty == true)
        #expect(occ == .zero)
    }

    @Test
    func `insert at index roundtrip`() throws {
        var slab = Slab<Int>(minimumCapacity: 3)
        let index: Index<Int> = 0
        try slab.insert(42, at: index)

        let occupied = slab.isOccupied(at: index)
        let occ = slab.occupancy
        #expect(occupied == true)
        #expect(occ == 1)

        let removed = try slab.remove(at: index)
        let empty = slab.isEmpty
        #expect(removed == 42)
        #expect(empty == true)
    }

    @Test
    func `insert auto finds first vacant`() throws {
        var slab = Slab<Int>(minimumCapacity: 3)
        let i0 = try slab.insert(10)
        let i1 = try slab.insert(20)
        let i2 = try slab.insert(30)

        let occ = slab.occupancy
        #expect(occ == 3)
        let r0 = try slab.remove(at: i0)
        let r1 = try slab.remove(at: i1)
        let r2 = try slab.remove(at: i2)
        #expect(r0 == 10)
        #expect(r1 == 20)
        #expect(r2 == 30)
        let empty = slab.isEmpty
        #expect(empty == true)
    }

    @Test
    func `insert occupied throws`() throws {
        var slab = Slab<Int>(minimumCapacity: 1)
        let index = try slab.insert(42)

        #expect(throws: Slab<Int>.Error.occupied) {
            try slab.insert(99, at: index)
        }
    }

    @Test(arguments: [1, UInt.max])
    func `an index outside the slab throws and changes nothing`(position: UInt) throws {
        var slab = Slab<Int>(minimumCapacity: 1)
        try slab.insert(42)
        let outside = Index<Int>(Ordinal(position))

        #expect(throws: Slab<Int>.Error.bounds) { try slab.insert(99, at: outside) }
        #expect(throws: Slab<Int>.Error.vacant) { try slab.remove(at: outside) }
        #expect(throws: Slab<Int>.Error.vacant) { try slab.update(at: outside, with: 99) }
        let occupied = slab.isOccupied(at: outside)
        let value = slab.peek(at: outside)
        let count = slab.count
        #expect(!occupied)
        #expect(value == nil)
        #expect(count == 1)
    }

    @Test(.timeLimit(.minutes(1)))
    func `an unchecked insert stops at an occupied slot and past the last one`() async {
        await #expect(processExitsWith: .failure) {
            var slab = Slab<Int>(minimumCapacity: 1)
            slab.insert(1, __unchecked: 0)
            slab.insert(2, __unchecked: 0)
        }
        await #expect(processExitsWith: .failure) {
            var slab = Slab<Int>(minimumCapacity: 1)
            slab.insert(1, __unchecked: 1)
        }
    }

    @Test(.timeLimit(.minutes(1)))
    func `an unchecked removal stops at a vacant slot`() async {
        await #expect(processExitsWith: .failure) {
            var slab = Slab<Int>(minimumCapacity: 1)
            _ = slab.remove(__unchecked: 0)
        }
    }

    @Test
    func `insert full throws`() throws {
        var slab = Slab<Int>(minimumCapacity: 1)
        _ = try slab.insert(42)

        #expect(throws: Slab<Int>.Error.full) {
            try slab.insert(99)
        }
    }

    @Test
    func `remove vacant throws`() {
        var slab = Slab<Int>(minimumCapacity: 1)
        let index: Index<Int> = 0

        #expect(throws: Slab<Int>.Error.vacant) {
            try slab.remove(at: index)
        }
    }

    @Test
    func `update swaps element`() throws {
        var slab = Slab<Int>(minimumCapacity: 1)
        let index = try slab.insert(42)

        let old = try slab.update(at: index, with: 99)
        #expect(old == 42)

        let current = try slab.remove(at: index)
        #expect(current == 99)
    }

    @Test
    func `update vacant throws`() {
        var slab = Slab<Int>(minimumCapacity: 1)
        let index: Index<Int> = 0

        #expect(throws: Slab<Int>.Error.vacant) {
            try slab.update(at: index, with: 42)
        }
    }

    @Test
    func `peek returns element without removing`() throws {
        var slab = Slab<Int>(minimumCapacity: 1)
        let index = try slab.insert(42)

        let peeked = slab.peek(at: index)
        let occupied = slab.isOccupied(at: index)
        #expect(peeked == 42)
        #expect(occupied == true)
    }

    @Test
    func `peek vacant returns nil`() {
        let slab = Slab<Int>(minimumCapacity: 1)
        let index: Index<Int> = 0
        let peeked = slab.peek(at: index)
        #expect(peeked == nil)
    }

    @Test
    func `vacancy returns first empty slot`() throws {
        var slab = Slab<Int>(minimumCapacity: 3)
        let i0 = try slab.insert(10)
        _ = try slab.insert(20)

        _ = try slab.remove(at: i0)

        let vacant = slab.vacancy()
        #expect(vacant == i0)
    }

    @Test
    func `isFull when all slots occupied`() throws {
        var slab = Slab<Int>(minimumCapacity: 2)

        while !slab.isFull() {

            slab.insert(0, __unchecked: slab.vacancy()!)
        }
        let full = slab.isFull()
        let vacant = slab.vacancy()
        #expect(full == true)
        #expect(vacant == nil)
    }

    @Test
    func `an unchecked removal gives the element back and vacates only its slot`() {
        var slab = Slab<Int>(minimumCapacity: 4)
        slab.insert(10, __unchecked: 0)
        slab.insert(20, __unchecked: 2)

        let removed = slab.remove(__unchecked: 0)
        let first = slab.isOccupied(at: 0)
        let kept = slab.peek(at: 2)
        #expect(removed == 10)
        #expect(!first)
        #expect(kept == 20)
    }

    @Test
    func `take gives back the column with its elements`() throws {
        var slab = Slab<Int>(minimumCapacity: 4)
        let index = try slab.insert(10)

        let rebuilt = __Slab(column: slab.take())
        let kept = rebuilt.peek(at: index)
        #expect(kept == 10)
    }

    @Test
    func `slot reuse after removal`() throws {
        var slab = Slab<Int>(minimumCapacity: 4)
        let slot = try slab.insert(10)
        _ = try slab.remove(at: slot)
        try slab.insert(20, at: slot)
        let removed = try slab.remove(at: slot)
        #expect(removed == 20)
    }

    @Test
    func `removeAll clears all slots`() throws {
        var slab = Slab<Int>(minimumCapacity: 3)
        _ = try slab.insert(10)
        _ = try slab.insert(20)
        _ = try slab.insert(30)

        slab.removeAll()
        let empty = slab.isEmpty
        let occ = slab.occupancy
        #expect(empty == true)
        #expect(occ == .zero)
    }

    @Test
    func `drain removes all elements`() throws {
        var slab = Slab<Int>(minimumCapacity: 3)
        _ = try slab.insert(10)
        _ = try slab.insert(20)
        _ = try slab.insert(30)

        var drained: [Int] = []
        slab.drain { drained.append($0) }
        let empty = slab.isEmpty
        #expect(empty == true)
        #expect(drained.sorted() == [10, 20, 30])
    }
}
