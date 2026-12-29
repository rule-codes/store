public import Index
public import Ordinal
public import Tagged

public protocol __StoreProtocol: ~Copyable {

    associatedtype Element: ~Copyable

    var capacity: Index<Element>.Count { get }

    subscript(slot: Index<Element>) -> Element { get set }

    @unsafe
    subscript(slot: Index<Element>, below count: Index<Element>.Count) -> Element { get set }

    mutating func initialize(at slot: Index<Element>, to element: consuming Element)

    mutating func move(at slot: Index<Element>) -> Element

    mutating func deinitialize(range: Swift.Range<Index<Element>>)

    mutating func swapAt(_ i: Index<Element>, _ j: Index<Element>)

    @unsafe
    mutating func swapAt(_ i: Index<Element>, _ j: Index<Element>, below count: Index<Element>.Count)

    mutating func moveInitialize(
        from source: Index<Element>,
        to destination: Index<Element>,
        count: Index<Element>.Count
    )

    mutating func unshare()
}

extension __StoreProtocol where Self: ~Copyable {

    @inlinable
    public mutating func unshare() {}
}

extension __StoreProtocol where Self: ~Copyable {

    @inlinable
    public mutating func swapAt(_ i: Index<Element>, _ j: Index<Element>) {
        guard i != j else { return }
        let a = move(at: i)
        let b = move(at: j)
        initialize(at: i, to: b)
        initialize(at: j, to: a)
    }
}

extension __StoreProtocol where Self: ~Copyable {

    @unsafe
    @inlinable
    public subscript(slot: Index<Element>, below count: Index<Element>.Count) -> Element {
        _read {
            precondition(slot < count.map(Ordinal.init), "Store.Protocol: the slot must be below the count")
            yield self[slot]
        }
        _modify {
            precondition(slot < count.map(Ordinal.init), "Store.Protocol: the slot must be below the count")
            yield &self[slot]
        }
    }

    @unsafe
    @inlinable
    public mutating func swapAt(
        _ i: Index<Element>,
        _ j: Index<Element>,
        below count: Index<Element>.Count
    ) {
        let end = count.map(Ordinal.init)
        precondition(i < end && j < end, "Store.Protocol: both slots must be below the count")
        swapAt(i, j)
    }
}

extension Store::Store {

    public typealias `Protocol` = __StoreProtocol
}
