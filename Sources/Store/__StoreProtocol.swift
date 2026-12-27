public import Cardinal
import Difference
public import Index
public import Ordinal
public import Tagged

extension __StoreProtocol where Self: ~Copyable {

    @inlinable
    public mutating func deinitialize(at slot: Index<Element>) {
        _ = move(at: slot)
    }

    @inlinable
    public mutating func deinitialize(range: Swift.Range<Index<Element>>) {
        var slot = range.lowerBound
        while slot < range.upperBound {
            _ = move(at: slot)
            slot = slot.successor.saturating()
        }
    }

    @inlinable
    public mutating func move(from source: Index<Element>, to destination: Index<Element>) {
        guard source != destination else { return }
        initialize(at: destination, to: move(at: source))
    }

    @inlinable
    public mutating func moveInitialize(
        from source: Index<Element>,
        to destination: Index<Element>,
        count: Index<Element>.Count
    ) {
        guard source != destination else { return }
        let end: Index<Element> = count.map(Ordinal.init)
        if destination > source {

            var offset = end
            while offset > .zero {
                offset = offset.predecessor.saturating()
                move(
                    from: source.advance.saturating(by: offset.map(Cardinal.init)),
                    to: destination.advance.saturating(by: offset.map(Cardinal.init))
                )
            }
        } else {

            var offset: Index<Element> = .zero
            while offset < end {
                move(
                    from: source.advance.saturating(by: offset.map(Cardinal.init)),
                    to: destination.advance.saturating(by: offset.map(Cardinal.init))
                )
                offset = offset.successor.saturating()
            }
        }
    }
}
