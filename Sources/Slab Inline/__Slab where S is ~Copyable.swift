#if Finite
    import Bit
    public import Buffer
    public import Buffer_Slab
    public import Finite
    public import Index
    public import Memory
    public import Slab
    public import Storage

    extension __Slab where S: ~Copyable, S: Buffer.`Protocol` {

        public typealias Inline<let n: Int> =
            __Slab<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<S.Element>>.Slab.Inline<n>>
    }

    extension __Slab where S: ~Copyable {

        @inlinable
        public init<E: ~Copyable, let n: Int>()
        where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Slab.Inline<n> {
            self.init(
                column: Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Slab.Inline()
            )
        }
    }

    extension __Slab where S: ~Copyable {

        @inlinable
        public func isFull<E: ~Copyable, let n: Int>() -> Bool
        where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Slab.Inline<n> {
            column.isFull
        }

        @inlinable
        public func isOccupied<E: ~Copyable, let n: Int>(at index: Index<E>.Bounded<n>) -> Bool
        where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Slab.Inline<n> {
            column.isOccupied(at: Index<Bit>(index.retag(Bit.self)))
        }

        @inlinable
        public func vacancy<E: ~Copyable, let n: Int>() -> Index<E>.Bounded<n>?
        where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Slab.Inline<n> {
            column.vacancy().flatMap { $0.retag(E.self).bounded() as Index<E>.Bounded<n>? }
        }
    }

    extension __Slab where S: ~Copyable {

        @inlinable
        public mutating func insert<E: ~Copyable, let n: Int>(
            _ element: consuming E,
            at index: Index<E>.Bounded<n>
        ) throws(Error)
        where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Slab.Inline<n> {
            do throws(S.Error) {
                try column.insert(consume element, at: Index<Bit>(index.retag(Bit.self)))
            } catch {
                throw error == .occupied ? .occupied : .bounds
            }
        }

        @inlinable
        public mutating func insert<E: ~Copyable, let n: Int>(
            _ element: consuming E,
            __unchecked index: Index<E>.Bounded<n>
        ) where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Slab.Inline<n> {
            do throws(S.Error) {
                try column.insert(consume element, at: Index<Bit>(index.retag(Bit.self)))
            } catch {
                preconditionFailure("insert at a slot that is occupied or outside the slab")
            }
        }

        @inlinable
        public mutating func remove<E: ~Copyable, let n: Int>(
            at index: Index<E>.Bounded<n>
        ) throws(Error) -> E
        where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Slab.Inline<n> {
            guard let element = column.remove(at: Index<Bit>(index.retag(Bit.self))) else { throw .vacant }
            return element
        }

        @inlinable
        public mutating func remove<E: ~Copyable, let n: Int>(
            __unchecked index: Index<E>.Bounded<n>
        ) -> E where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Slab.Inline<n> {
            guard let element = column.remove(at: Index<Bit>(index.retag(Bit.self))) else {
                preconditionFailure("remove at a slot that is vacant or outside the slab")
            }
            return element
        }
    }

    extension __Slab where S: ~Copyable {

        @discardableResult
        @inlinable
        public mutating func insert<E: ~Copyable, let n: Int>(
            _ element: consuming E
        ) throws(Error) -> Index<E>.Bounded<n>
        where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Slab.Inline<n> {
            guard let slot: Index<E>.Bounded<n> = vacancy() else { throw .full }
            try insert(consume element, at: slot)
            return slot
        }

        @inlinable
        public mutating func update<E: ~Copyable, let n: Int>(
            at index: Index<E>.Bounded<n>,
            with element: consuming E
        ) throws(Error) -> E
        where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Slab.Inline<n> {
            do throws(S.Error) {
                return try column.update(at: Index<Bit>(index.retag(Bit.self)), with: consume element)
            } catch {
                throw .vacant
            }
        }

        @inlinable
        public mutating func removeAll<E: ~Copyable, let n: Int>()
        where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Slab.Inline<n> {
            column.removeAll()
        }
    }

    extension __Slab where S: ~Copyable {

        @inlinable
        public func peek<E, let n: Int>(at index: Index<E>.Bounded<n>) -> E?
        where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Slab.Inline<n> {
            column.peek(at: Index<Bit>(index.retag(Bit.self)))
        }
    }
#endif
