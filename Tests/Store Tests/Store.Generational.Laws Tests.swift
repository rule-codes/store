import Cardinal
import Ordinal
import Store
import Store_Test_Support
import Testing

private struct Slots: Store::Store.Generational.`Protocol` {
    private var elements: [Int?] = []
    private var generations: [Int] = []

    mutating func unshare() {}

    mutating func insert(_ element: consuming Int) -> Store::Store.Generational.Handle {
        let index = elements.firstIndex(of: nil) ?? elements.count
        if index == elements.count {
            elements.append(nil)
            generations.append(0)
        }
        elements[index] = element
        generations[index] += 1
        return Store::Store.Generational.Handle(
            index: Ordinal(UInt(index)),
            generation: Cardinal(UInt(generations[index]))
        )
    }

    mutating func remove(_ handle: Store::Store.Generational.Handle) -> Int? {
        guard generations[handle.index] == handle.generation else { return nil }
        defer { elements[handle.index] = nil }
        return elements[handle.index]
    }

    subscript(_ handle: Store::Store.Generational.Handle) -> Int {
        get {
            precondition(generations[handle.index] == handle.generation)
            return elements[handle.index]!
        }
        set {
            precondition(generations[handle.index] == handle.generation)
            elements[handle.index] = newValue
        }
    }
}

extension Store::Store.Laws {
    @Suite struct Generations {

        @Test
        func `A handle reaches its own element until removed and never the one that takes its slot`() {
            var slots = Slots()
            let keeps = Store::Store.Laws.generations(&slots, first: 7, second: 9)
            #expect(keeps)
        }
    }
}
