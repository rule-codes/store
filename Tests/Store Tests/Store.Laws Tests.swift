import Store_Test_Support
import Testing

extension `Heap Store`: Store.Direct {
    typealias Bounded = Int
}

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
    }
}
