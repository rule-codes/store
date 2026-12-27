public import Cardinal
import Difference
public import Index
public import Ordinal
public import Tagged

extension Store::Store.Inline where Element: ~Copyable {

    @inlinable
    public var capacity: Index<Element>.Count { Index<Element>.Count(UInt(clamping: n)) }

    @inlinable
    public var count: Index<Element>.Count { _initialization.count }

    @inlinable
    public var isEmpty: Bool { _initialization.isEmpty }

    @inlinable
    public var initialization: Store::Store.Initialization<Element> {
        get { _initialization }
        set {
            newValue.forEach { range in
                precondition(
                    range.upperBound <= capacity.map(Ordinal.init),
                    "Store.Inline.initialization: every slot must be within the capacity"
                )
            }
            _initialization = newValue
        }
    }
}

extension Store::Store.Inline where Element: ~Copyable {

    @inlinable
    package func _offset(of slot: Index<Element>) -> Int {
        precondition(
            slot < capacity.map(Ordinal.init),
            "Store.Inline: the slot must be within the capacity"
        )
        return Int(bitPattern: slot)
    }

    @inlinable
    package func _readBase() -> UnsafePointer<Element> {
        withUnsafePointer(to: _storage) {
            unsafe UnsafeRawPointer($0).assumingMemoryBound(to: Element.self)
        }
    }

    @inlinable
    package mutating func _withBase<Result: ~Copyable>(
        _ body: (UnsafeMutablePointer<Element>) -> Result
    ) -> Result {
        withUnsafeMutablePointer(to: &_storage) {
            unsafe body(UnsafeMutableRawPointer($0).assumingMemoryBound(to: Element.self))
        }
    }
}

extension Store::Store.Inline where Element: ~Copyable {

    @inlinable
    public subscript(slot: Index<Element>) -> Element {
        _read {
            let pointer = unsafe _readBase() + _offset(of: slot)
            yield unsafe pointer.pointee
        }
        _modify {
            let offset = _offset(of: slot)
            let pointer = unsafe _withBase { unsafe $0 + offset }
            yield &(unsafe pointer.pointee)
        }
    }

    @inlinable
    public mutating func initialize(at slot: Index<Element>, to element: consuming Element) {
        let offset = _offset(of: slot)
        do {
            _initialization = try _initialization.inserting(slot)
        } catch {
            preconditionFailure(
                "Store.Inline.initialize(at:to:): the slot must be vacant and leave at most two ranges"
            )
        }
        let pointer = unsafe _withBase { unsafe $0 + offset }
        unsafe pointer.initialize(to: element)
    }

    @inlinable
    public mutating func move(at slot: Index<Element>) -> Element {
        do {
            _initialization = try _initialization.removing(slot)
        } catch {
            preconditionFailure(
                "Store.Inline.move(at:): the slot must be initialized and leave at most two ranges"
            )
        }
        return unsafe _withBase { unsafe ($0 + Int(bitPattern: slot)).move() }
    }

    @inlinable
    public mutating func swapAt(_ i: Index<Element>, _ j: Index<Element>) {
        precondition(
            _initialization.contains(i) && _initialization.contains(j),
            "Store.Inline.swapAt(_:_:): both slots must be initialized"
        )
        guard i != j else { return }
        unsafe _withBase { base in
            let first = unsafe base + Int(bitPattern: i)
            let second = unsafe base + Int(bitPattern: j)
            let element = unsafe first.move()
            unsafe first.moveInitialize(from: second, count: 1)
            unsafe second.initialize(to: element)
        }
    }
}

extension Store::Store.Inline: Store::Store.`Protocol` where Element: ~Copyable {}
