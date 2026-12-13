extension __StoreLedgeredProtocol where Self: ~Copyable, Element: Equatable {

    @inlinable
    public func contains(_ element: borrowing Element) -> Bool {
        contains { $0 == element }
    }
}
