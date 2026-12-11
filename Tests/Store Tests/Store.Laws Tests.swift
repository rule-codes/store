import Store_Test_Support
import Testing

extension `Heap Store`: Store.Direct {
    typealias Bounded = Int
}

private final class Box {
    let value: Int

    init(_ value: Int) { self.value = value }
}

private typealias Plane<Element: ~Copyable> = Store.Inline<Element, 4>

extension Store::Store.Laws {
    @Suite struct Unit {

        @Test
        func `A direct store hands back what its slots were given`() {
            var store = `Heap Store`<Int>(capacity: Index<Int>.Count(8))
            #expect(
                Store.Laws.direct(
                    &store,
                    at: Index<Int>(1),
                    and: Index<Int>(5),
                    write: 7,
                    rewrite: 9
                )
            )
        }

        @Test
        func `Moving an element out leaves its slot vacant and reusable in every store`() {
            var heap = `Heap Store`<Int>(capacity: Index<Int>.Count(4))
            var inline = Plane<Int>()
            var split = Store.Split(lanes: Plane<UInt8>(), elements: Plane<Int>())
            let heapKeeps = Store.Laws.reusable(&heap, at: 2, write: 7, rewrite: 9)
            let inlineKeeps = Store.Laws.reusable(&inline, at: 2, write: 7, rewrite: 9)
            let splitKeeps = Store.Laws.reusable(&split, at: 2, write: 7, rewrite: 9)
            #expect(heapKeeps)
            #expect(inlineKeeps)
            #expect(splitKeeps)
        }

        @Test
        func `Deinitializing a range destroys each of its elements in every store`() {
            var heap = `Heap Store`<Box>(capacity: Index<Box>.Count(4))
            var inline = Plane<Box>()
            var split = Store.Split(lanes: Plane<UInt8>(), elements: Plane<Box>())
            let heapKeeps = Store.Laws.destroying(&heap, range: 1..<3) { Box(1) }
            let inlineKeeps = Store.Laws.destroying(&inline, range: 0..<4) { Box(2) }
            let splitKeeps = Store.Laws.destroying(&split, range: 1..<4) { Box(3) }
            #expect(heapKeeps)
            #expect(inlineKeeps)
            #expect(splitKeeps)
        }

        @Test
        func `Whole store operations visit exactly the ledger's slots first range then second`() {
            var store = Plane<Int>()
            store.initialize(at: 3, to: 30)
            store.initialize(at: 0, to: 10)
            store.initialize(at: 1, to: 20)
            let wrapped = Store.Laws.visiting(store)
            let empty = Store.Laws.visiting(Plane<Int>())
            #expect(wrapped)
            #expect(empty)
        }

        @Test
        func `Copying a ledgered store fills the same slots of the destination`() {
            var store = Plane<Int>()
            store.initialize(at: 3, to: 30)
            store.initialize(at: 0, to: 10)
            var destination = Plane<Int>()
            let keeps = Store.Laws.copying(store, to: &destination)
            #expect(keeps)
        }

        @Test
        func `Clearing a ledgered store leaves its ledger empty`() {
            var store = Plane<Int>()
            store.initialize(at: 3, to: 30)
            store.initialize(at: 0, to: 10)
            let keeps = Store.Laws.clearing(&store)
            #expect(keeps)
        }

        @Test
        func `Filling an empty ledgered store initializes every slot and names them all`() {
            var store = Plane<Int>()
            let keeps = Store.Laws.filling(&store, with: 7)
            #expect(keeps)
        }
    }
}
