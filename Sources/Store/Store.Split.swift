extension Store::Store {

    @frozen
    public struct Split<
        Lanes: Store::Store.`Protocol` & ~Copyable,
        Elements: Store::Store.`Protocol` & ~Copyable
    >: ~Copyable {

        @usableFromInline
        internal var _lanes: Lanes

        @usableFromInline
        internal var _elements: Elements

        @inlinable
        public init(lanes: consuming Lanes, elements: consuming Elements) {
            self._lanes = lanes
            self._elements = elements
        }
    }
}

extension Store::Store.Split where Lanes: ~Copyable, Elements: ~Copyable {

    public typealias Lane = Lanes.Element
}

extension Store::Store.Split: Swift.Copyable where Lanes: Swift.Copyable, Elements: Swift.Copyable {}

extension Store::Store.Split where Lanes: ~Copyable, Elements: ~Copyable {

    @inlinable
    public var lanes: Lanes {
        _read { yield _lanes }
        _modify { yield &_lanes }
    }

    @inlinable
    public var elements: Elements {
        _read { yield _elements }
        _modify { yield &_elements }
    }
}

extension Store::Store.Split: Swift.Sendable where Lanes: Swift.Sendable & ~Copyable, Elements: Swift.Sendable & ~Copyable {}
extension Store::Store.Split: Swift.Equatable where Lanes: Swift.Equatable, Elements: Swift.Equatable {}
extension Store::Store.Split: Swift.Hashable where Lanes: Swift.Hashable, Elements: Swift.Hashable {}
