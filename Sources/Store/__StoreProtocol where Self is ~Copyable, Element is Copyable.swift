import Difference
public import Index
public import Ordinal
public import Tagged

extension __StoreProtocol where Self: ~Copyable, Element: Copyable {

    @inlinable
    public mutating func fill(range: Swift.Range<Index<Element>>, with element: borrowing Element) {
        var slot = range.lowerBound
        while slot < range.upperBound {
            initialize(at: slot, to: copy element)
            slot = slot.successor.saturating()
        }
    }

    @inlinable
    package func _copy<Destination: __StoreProtocol & ~Copyable>(
        range: Swift.Range<Index<Element>>,
        to destination: inout Destination
    ) where Destination.Element == Element {
        var slot = range.lowerBound
        while slot < range.upperBound {
            destination.initialize(at: slot, to: self[slot])
            slot = slot.successor.saturating()
        }
    }

    @inlinable
    public func copy<Destination: __StoreProtocol & ~Copyable>(
        to destination: inout Destination,
        count: Index<Element>.Count
    ) where Destination.Element == Element {

        if case .one(let range) = Store::Store.Initialization<Element>.linear(count: count) {
            _copy(range: range, to: &destination)
        }
    }
}
