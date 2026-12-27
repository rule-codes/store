public import Store

extension Store::Store {

    public enum Laws {}
}

extension Store::Store.Laws {

    public static func direct<Value: __StoreDirectProtocol & ~Copyable>(
        _ store: inout Value,
        at first: Index<Value.Element>,
        and second: Index<Value.Element>,
        write: Value.Element,
        rewrite: Value.Element
    ) -> Bool
    where Value.Element: Copyable & Equatable {
        store.initialize(at: first, to: write)
        let read = store[first] == write
        store[first] = rewrite
        let moved = store.move(at: first) == rewrite

        store.initialize(at: first, to: write)
        store.initialize(at: second, to: rewrite)
        store.swapAt(first, second)
        let swapped = store.move(at: first) == rewrite && store.move(at: second) == write

        return read && moved && swapped
    }
}

extension Store::Store.Laws {

    public static func reusable<Value: Store::Store.`Protocol` & ~Copyable>(
        _ store: inout Value,
        at slot: Index<Value.Element>,
        write: Value.Element,
        rewrite: Value.Element
    ) -> Bool
    where Value.Element: Copyable & Equatable {
        store.initialize(at: slot, to: write)
        let first = store.move(at: slot) == write
        store.initialize(at: slot, to: rewrite)
        let read = store[slot] == rewrite
        let second = store.move(at: slot) == rewrite
        return first && read && second
    }

    public static func destroying<Value: Store::Store.`Protocol` & ~Copyable>(
        _ store: inout Value,
        range: Swift.Range<Index<Value.Element>>,
        make: () -> Value.Element
    ) -> Bool
    where Value.Element: Copyable & AnyObject {
        var references: [() -> Value.Element?] = []
        var slot = range.lowerBound
        while slot < range.upperBound {
            let element = make()
            weak let reference = element
            references.append { reference }
            store.initialize(at: slot, to: element)
            slot = slot.successor.saturating()
        }
        store.deinitialize(range: range)
        return references.allSatisfy { $0() == nil }
    }
}

extension Store::Store.Laws {

    public static func visiting<Value: Store::Store.Ledgered.`Protocol` & ~Copyable>(
        _ store: borrowing Value
    ) -> Bool
    where Value.Element: Copyable & Equatable {
        var expected: [Value.Element] = []
        store.initialization.forEach { range in
            var slot = range.lowerBound
            while slot < range.upperBound {
                expected.append(store[slot])
                slot = slot.successor.saturating()
            }
        }
        var visited: [Value.Element] = []
        store.forEach { visited.append($0) }
        let reduced = store.reduce(into: [Value.Element]()) { $0.append($1) }
        let found = expected.allSatisfy { element in store.contains(element) && store.contains { $0 == element } }
        let none = !store.contains { _ in false }
        return visited == expected && reduced == expected && found && none
    }

    public static func copying<
        Value: Store::Store.Ledgered.`Protocol` & ~Copyable,
        Destination: Store::Store.`Protocol` & ~Copyable
    >(
        _ store: borrowing Value,
        to destination: inout Destination
    ) -> Bool
    where Value.Element: Copyable & Equatable, Destination.Element == Value.Element {
        store.copy(to: &destination)
        var same = true
        store.initialization.forEach { range in
            var slot = range.lowerBound
            while slot < range.upperBound {
                same = same && destination[slot] == store[slot]
                slot = slot.successor.saturating()
            }
        }
        return same
    }

    public static func clearing<Value: Store::Store.Ledgered.`Protocol` & ~Copyable>(
        _ store: inout Value
    ) -> Bool {
        store.clear()
        return store.initialization.isEmpty
    }

    public static func filling<Value: Store::Store.Ledgered.`Protocol` & ~Copyable>(
        _ store: inout Value,
        with element: Value.Element
    ) -> Bool
    where Value.Element: Copyable & Equatable {
        store.fill(with: element)
        let ledger = store.initialization == .linear(count: store.capacity)
        var every = true
        var slot: Index<Value.Element> = .zero
        let upper: Index<Value.Element> = store.capacity.map(Ordinal.init)
        while slot < upper {
            every = every && store[slot] == element
            slot = slot.successor.saturating()
        }
        return ledger && every
    }
}
