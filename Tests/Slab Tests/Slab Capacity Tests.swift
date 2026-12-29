import Cardinal
import Slab
import Tagged
import Testing

extension `Slab Tests`.Unit {
    @Test
    func `init refuses a capacity whose bytes do not fit`() {
        #expect(throws: (any Swift.Error).self) { _ = try Slab<Int>(minimumCapacity: .init(Tagged<Int, Cardinal>(UInt.max))).count }
    }
}
