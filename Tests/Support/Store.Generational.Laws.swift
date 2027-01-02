public import Store

extension Store::Store.Laws {

    public static func generations<Value: Store::Store.Generational.`Protocol` & ~Copyable>(
        _ store: inout Value,
        first: Value.Element,
        second: Value.Element
    ) -> Bool
    where Value.Element: Copyable & Equatable {
        let one = store.insert(first)
        let two = store.insert(second)
        var keeps = one != two && store[one] == first && store[two] == second
        store.unshare()
        keeps = keeps && store[one] == first && store[two] == second
        store[one] = second
        keeps = keeps && store[one] == second && store[two] == second
        let removed = store.remove(one)
        let again = store.remove(one)
        keeps = keeps && removed == second && again == nil
        let three = store.insert(first)
        let stale = store.remove(one)
        keeps = keeps && three != one && stale == nil && store[three] == first
        let last = store.remove(two)
        let next = store.remove(three)
        return keeps && last == second && next == first
    }
}
