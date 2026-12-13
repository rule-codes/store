public import Cardinal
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
            slot += .one
        }
    }

    @inlinable
    public func copy<Destination: __StoreProtocol & ~Copyable>(
        to destination: inout Destination,
        count: Index<Element>.Count
    ) where Destination.Element == Element {

        var slot: Index<Element> = .zero
        let upper: Index<Element> = count.map(Ordinal.init)
        while slot < upper {
            destination.initialize(at: slot, to: self[slot])
            slot += .one
        }
    }
}
