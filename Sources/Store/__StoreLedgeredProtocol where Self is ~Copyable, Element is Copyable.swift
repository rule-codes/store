public import Cardinal
import Difference
public import Index
public import Ordinal
public import Tagged

extension __StoreLedgeredProtocol where Self: ~Copyable, Element: Copyable {

    @inlinable
    public mutating func fill(with element: borrowing Element) {
        precondition(initialization.isEmpty, "Store.fill(with:): the store must be vacant")
        let upper: Index<Element> = capacity.map(Ordinal.init)
        fill(range: .zero..<upper, with: element)
        initialization = .linear(count: capacity)
    }

    @inlinable
    public func copy<Destination: __StoreProtocol & ~Copyable>(
        to destination: inout Destination
    ) where Destination.Element == Element {

        initialization.forEach { range in
            var slot = range.lowerBound
            while slot < range.upperBound {
                destination.initialize(at: slot, to: self[slot])
                slot += .one
            }
        }
    }
}
