import Difference
public import Ordinal
public import Tagged

extension __StoreLedgeredProtocol where Self: ~Copyable, Element: Copyable {

    @inlinable
    public mutating func fill(with element: borrowing Element) {
        clear()
        let ledger = Store::Store.Initialization<Element>.linear(count: capacity)
        if case .one(let slots) = ledger { fill(range: slots, with: element) }
        initialization = ledger
    }

    @inlinable
    public func copy<Destination: __StoreProtocol & ~Copyable>(
        to destination: inout Destination
    ) where Destination.Element == Element {

        initialization.forEach { range in _copy(range: range, to: &destination) }
    }
}
