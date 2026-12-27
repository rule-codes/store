public import Cardinal
public import Index
public import Ordinal
public import Tagged

extension Store::Store {

    @frozen public enum Initialization<Element: ~Copyable & ~Escapable>: Hashable {

        case empty

        case one(Swift.Range<Index::Index<Element>>)

        case two(
            first: Swift.Range<Index::Index<Element>>,
            second: Swift.Range<Index::Index<Element>>
        )
    }
}

extension Store::Store.Initialization where Element: ~Copyable & ~Escapable {

    @inlinable
    public var count: Index::Index<Element>.Count {
        switch self {
        case .empty:
            return .zero

        case .one(let span):
            return span.count

        case .two(let first, let second):
            guard second.upperBound <= first.lowerBound || first.upperBound <= second.lowerBound else {
                return Self._span(
                    from: min(first.lowerBound, second.lowerBound),
                    to: max(first.upperBound, second.upperBound)
                ).count
            }
            return first.count.add.saturating(second.count)
        }
    }

    @inlinable
    public var isEmpty: Bool {
        switch self {
        case .empty:
            return true

        case .one(let span):
            return span.isEmpty

        case .two(let first, let second):
            return first.isEmpty && second.isEmpty
        }
    }
}

extension Store::Store.Initialization where Element: ~Copyable & ~Escapable {

    @inlinable
    public var isPrefixShaped: Bool {
        switch self {
        case .empty:
            return true

        case .one(let range):
            return range.lowerBound == .zero

        case .two:
            return false
        }
    }
}

extension Store::Store.Initialization where Element: ~Copyable & ~Escapable {

    @inlinable
    public func forEach<E: Swift.Error>(
        _ body: (Swift.Range<Index<Element>>) throws(E) -> Void
    ) throws(E) {
        switch self {
        case .empty: break
        case .one(let range): try body(range)

        case .two(let first, let second):
            try body(first)
            try body(second)
        }
    }
}

extension Store::Store.Initialization where Element: ~Copyable & ~Escapable {

    @inlinable
    public func linearize(
        _ body: (Swift.Range<Index<Element>>, _ offset: Index<Element>) -> Void
    ) {
        switch self {
        case .empty: break
        case .one(let range): body(range, .zero)

        case .two(let first, let second):
            body(first, .zero)
            body(second, first.count.map(Ordinal.init))
        }
    }
}

extension Store::Store.Initialization where Element: ~Copyable & ~Escapable {

    @inlinable
    public static func linear(count: Index<Element>.Count) -> Self {
        guard count > .zero else { return .empty }
        return .one(Self._span(from: .zero, to: count.map(Ordinal.init)))
    }
}

extension Store::Store.Initialization where Element: ~Copyable & ~Escapable {

    @inlinable
    public func contains(_ slot: Index<Element>) -> Bool {
        switch self {
        case .empty:
            return false

        case .one(let range):
            return range.contains(slot)

        case .two(let first, let second):
            return first.contains(slot) || second.contains(slot)
        }
    }
}

extension Store::Store.Initialization where Element: ~Copyable & ~Escapable {

    @inlinable
    package static func _span(
        from lower: Index<Element>,
        to upper: Index<Element>
    ) -> Swift.Range<Index<Element>> {
        guard lower < upper else { return upper..<upper }
        return lower..<upper
    }

    @inlinable
    package static func _normalized(
        _ first: Swift.Range<Index<Element>>,
        _ second: Swift.Range<Index<Element>>
    ) -> Self {
        if first.isEmpty { return second.isEmpty ? .empty : .one(second) }
        if second.isEmpty { return .one(first) }
        if first.upperBound == second.lowerBound {
            return .one(Self._span(from: first.lowerBound, to: second.upperBound))
        }
        if second.upperBound == first.lowerBound {
            return .one(Self._span(from: second.lowerBound, to: first.upperBound))
        }
        return .two(first: first, second: second)
    }

    @inlinable
    package static func _extending(
        _ range: Swift.Range<Index<Element>>,
        with slot: Swift.Range<Index<Element>>
    ) -> Swift.Range<Index<Element>>? {
        if slot.lowerBound == range.upperBound {
            return Self._span(from: range.lowerBound, to: slot.upperBound)
        }
        if slot.upperBound == range.lowerBound {
            return Self._span(from: slot.lowerBound, to: range.upperBound)
        }
        return nil
    }

    @inlinable
    package static func _inserting(
        _ single: Swift.Range<Index<Element>>,
        into range: Swift.Range<Index<Element>>
    ) throws(Self.Error) -> Self {
        guard !range.contains(single.lowerBound) else { throw .initialized }
        if range.isEmpty { return .one(single) }
        if let extended = Self._extending(range, with: single) { return .one(extended) }
        return single.lowerBound > range.lowerBound
            ? .two(first: single, second: range)
            : .two(first: range, second: single)
    }

    @inlinable
    package static func _inserting(
        _ single: Swift.Range<Index<Element>>,
        into first: Swift.Range<Index<Element>>,
        _ second: Swift.Range<Index<Element>>
    ) throws(Self.Error) -> Self {
        if first.isEmpty { return try Self._inserting(single, into: second) }
        if second.isEmpty { return try Self._inserting(single, into: first) }
        guard !first.contains(single.lowerBound), !second.contains(single.lowerBound) else {
            throw .initialized
        }
        if let extended = Self._extending(first, with: single) { return Self._normalized(extended, second) }
        if let extended = Self._extending(second, with: single) { return Self._normalized(first, extended) }
        throw .fragmented
    }

    @inlinable
    public func inserting(_ slot: Index<Element>) throws(Self.Error) -> Self {
        let next = slot.successor.saturating()
        guard slot < next else { throw .unrepresentable }
        switch self {
        case .empty:
            return .one(slot..<next)

        case .one(let range):
            return try Self._inserting(slot..<next, into: range)

        case .two(let first, let second):
            return try Self._inserting(slot..<next, into: first, second)
        }
    }

    @inlinable
    package static func _removing(
        _ slot: Index<Element>,
        from range: Swift.Range<Index<Element>>
    ) throws(Self.Error) -> (
        below: Swift.Range<Index<Element>>, above: Swift.Range<Index<Element>>
    ) {
        guard range.contains(slot) else { throw .vacant }
        return (
            Self._span(from: range.lowerBound, to: slot),
            Self._span(from: slot.successor.saturating(), to: range.upperBound)
        )
    }

    @inlinable
    package static func _removing(
        _ slot: Index<Element>,
        from first: Swift.Range<Index<Element>>,
        _ second: Swift.Range<Index<Element>>
    ) throws(Self.Error) -> Self {
        let isFirst = first.contains(slot)
        let other = isFirst ? second : first
        let (below, above) = try Self._removing(slot, from: isFirst ? first : second)
        guard !other.isEmpty else { return Self._normalized(below, above) }
        guard below.isEmpty || above.isEmpty else { throw .fragmented }
        let remaining = below.isEmpty ? above : below
        return isFirst
            ? Self._normalized(remaining, other)
            : Self._normalized(other, remaining)
    }

    @inlinable
    public func removing(_ slot: Index<Element>) throws(Self.Error) -> Self {
        switch self {
        case .empty:
            throw .vacant

        case .one(let range):
            let (below, above) = try Self._removing(slot, from: range)
            return Self._normalized(below, above)

        case .two(let first, let second):
            return try Self._removing(slot, from: first, second)
        }
    }
}
