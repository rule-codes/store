public import Store

extension Store::Store {

    @frozen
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
