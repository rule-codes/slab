import Bit
public import Buffer
public import Buffer_Slab
public import Index
public import Memory
public import Storage

@_documentation(visibility: public)
@frozen
public struct __Slab<S: ~Copyable>: ~Copyable {

    @usableFromInline
    package var column: S

    @inlinable
    public init(column: consuming S) { self.column = column }
}

extension __Slab where S: ~Copyable {

    @inlinable
    public consuming func take() -> S { column }
}

extension __Slab: Copyable where S: Copyable {}
extension __Slab: Sendable where S: Sendable & ~Copyable {}

extension __Slab where S: ~Copyable, S: Buffer.`Protocol` {

    @inlinable
    public var count: Index<S.Element>.Count { column.count }

    @inlinable
    public var occupancy: Index<S.Element>.Count { column.count }

    @inlinable
    public var isEmpty: Bool { column.isEmpty }
}

extension __Slab where S: ~Copyable {

    @inlinable
    public init<E: ~Copyable>()
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Slab.Bounded {
        self.init(
            column: Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Slab.Bounded(
                minimumCapacity: .zero
            )
        )
    }

    @inlinable
    public init<E: ~Copyable>(minimumCapacity: Index<E>.Count)
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Slab.Bounded {
        self.init(
            column: Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Slab.Bounded(
                minimumCapacity: minimumCapacity
            )
        )
    }
}

extension __Slab where S: ~Copyable {

    @inlinable
    public func isFull<E: ~Copyable>() -> Bool
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Slab.Bounded {
        column.isFull
    }

    @inlinable
    public func isOccupied<E: ~Copyable>(at index: Index<E>) -> Bool
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Slab.Bounded {
        column.isOccupied(at: index.retag(Bit.self))
    }

    @inlinable
    public func vacancy<E: ~Copyable>() -> Index<E>?
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Slab.Bounded {
        column.vacancy()?.retag(E.self)
    }
}

extension __Slab where S: ~Copyable {

    @inlinable
    public mutating func insert<E: ~Copyable>(
        _ element: consuming E,
        at index: Index<E>
    ) throws(Error)
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Slab.Bounded {
        do throws(S.Error) {
            try column.insert(consume element, at: index.retag(Bit.self))
        } catch {
            throw error == .occupied ? .occupied : .bounds
        }
    }

    @inlinable
    public mutating func insert<E: ~Copyable>(
        _ element: consuming E,
        __unchecked index: Index<E>
    ) where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Slab.Bounded {
        do throws(S.Error) {
            try column.insert(consume element, at: index.retag(Bit.self))
        } catch {
            preconditionFailure("insert at a slot that is occupied or outside the slab")
        }
    }

    @inlinable
    public mutating func remove<E: ~Copyable>(
        at index: Index<E>
    ) throws(Error) -> E
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Slab.Bounded {
        guard let element = column.remove(at: index.retag(Bit.self)) else { throw .vacant }
        return element
    }

    @inlinable
    public mutating func remove<E: ~Copyable>(
        __unchecked index: Index<E>
    ) -> E where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Slab.Bounded {
        guard let element = column.remove(at: index.retag(Bit.self)) else {
            preconditionFailure("remove at a slot that is vacant or outside the slab")
        }
        return element
    }
}

extension __Slab where S: ~Copyable {

    @discardableResult
    @inlinable
    public mutating func insert<E: ~Copyable>(
        _ element: consuming E
    ) throws(Error) -> Index<E>
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Slab.Bounded {
        guard let slot: Index<E> = vacancy() else {
            throw .full
        }
        try insert(consume element, at: slot)
        return slot
    }

    @inlinable
    public mutating func update<E: ~Copyable>(
        at index: Index<E>,
        with element: consuming E
    ) throws(Error) -> E
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Slab.Bounded {
        do throws(S.Error) {
            return try column.update(at: index.retag(Bit.self), with: consume element)
        } catch {
            throw .vacant
        }
    }

    @inlinable
    public mutating func removeAll<E: ~Copyable>()
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Slab.Bounded {
        column.removeAll()
    }
}

extension __Slab where S: ~Copyable {

    @inlinable
    public mutating func drain<E: ~Copyable>(_ body: (consuming E) -> Void)
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Slab.Bounded {
        column.drain(body)
    }
}

extension __Slab where S: ~Copyable {

    @inlinable
    public func peek<E>(at index: Index<E>) -> E?
    where S == Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<E>>.Slab.Bounded {
        column.peek(at: index.retag(Bit.self))
    }
}
