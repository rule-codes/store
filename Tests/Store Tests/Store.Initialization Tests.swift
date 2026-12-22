import Cardinal
import Index
import Ordinal
import Store
import Tagged
import Testing

enum `Store.Initialization Tests` {}

extension `Store.Initialization Tests` {
    @Suite
    struct `Store initialization ledgers preserve occupied ranges counts and visitation order` {

        @Test
        func `linear(count:) of zero is .empty`() {
            let ledger = Store::Store.Initialization<Int>.linear(count: .zero)
            #expect(ledger == .empty)
            #expect(ledger.isEmpty)
            #expect(ledger.count == .zero)
        }

        @Test
        func `linear(count:) covers 0..<count`() {
            let ledger = Store::Store.Initialization<Int>.linear(count: 3)
            #expect(ledger == .one(Swift.Range<Index<Int>>(start: .zero, count: 3)))
            #expect(!ledger.isEmpty)
            #expect(ledger.count == 3)
        }

        @Test
        func `.two counts both spans`() {
            let first = Swift.Range<Index<Int>>(start: .zero, count: 3)
            let second = Swift.Range<Index<Int>>(start: Index<Int>(6), count: 2)
            let ledger = Store::Store.Initialization<Int>.two(first: first, second: second)
            #expect(ledger.count == 5)
            #expect(!ledger.isEmpty)
        }

        @Test
        func `.empty is empty`() {
            let ledger = Store::Store.Initialization<Int>.empty
            #expect(ledger.isEmpty)
            #expect(ledger.count == .zero)
        }

        @Test
        func `isPrefixShaped is true for .empty`() {
            let ledger = Store::Store.Initialization<Int>.empty
            #expect(ledger.isPrefixShaped)
        }

        @Test
        func `isPrefixShaped is true for .one starting at zero`() {
            let ledger = Store::Store.Initialization<Int>.linear(count: 3)
            #expect(ledger.isPrefixShaped)
        }

        @Test
        func `isPrefixShaped is false for .one NOT starting at zero`() {
            let range = Swift.Range<Index<Int>>(start: Index<Int>(2), count: 3)
            let ledger = Store::Store.Initialization<Int>.one(range)
            #expect(!ledger.isPrefixShaped)
        }

        @Test
        func `isPrefixShaped is false for .two (wrapped)`() {
            let first = Swift.Range<Index<Int>>(start: Index<Int>(6), count: 2)
            let second = Swift.Range<Index<Int>>(start: .zero, count: 3)
            let ledger = Store::Store.Initialization<Int>.two(first: first, second: second)
            #expect(!ledger.isPrefixShaped)
        }

        @Test
        func `forEach visits ranges in order`() {
            let first = Swift.Range<Index<Int>>(start: .zero, count: 3)
            let second = Swift.Range<Index<Int>>(start: Index<Int>(6), count: 2)
            let ledger = Store::Store.Initialization<Int>.two(first: first, second: second)

            var visited: [Swift.Range<Index<Int>>] = []
            ledger.forEach { visited.append($0) }
            #expect(visited == [first, second])

            var emptyVisited = 0
            Store::Store.Initialization<Int>.empty.forEach { _ in emptyVisited += 1 }
            #expect(emptyVisited == 0)
        }

        @Test
        func `linearize packs disjoint ranges into contiguous offsets`() {

            let first = Swift.Range<Index<Int>>(start: Index<Int>(6), count: 2)
            let second = Swift.Range<Index<Int>>(start: .zero, count: 3)
            let ledger = Store::Store.Initialization<Int>.two(first: first, second: second)

            var visits: [(Swift.Range<Index<Int>>, Index<Int>)] = []
            ledger.linearize { range, offset in visits.append((range, offset)) }

            #expect(visits.count == 2)
            #expect(visits[0].0 == first)
            #expect(visits[0].1 == .zero)
            #expect(visits[1].0 == second)
            #expect(visits[1].1 == Index<Int>(2))
        }

        @Test
        func `Store initialization equality distinguishes range payloads and empty state`() {
            let a = Store::Store.Initialization<Int>.linear(count: 3)
            let b = Store::Store.Initialization<Int>.linear(count: 3)
            let c = Store::Store.Initialization<Int>.linear(count: 4)
            #expect(a == b)
            #expect(a != c)
            #expect(Store::Store.Initialization<Int>.empty != a)
        }
    }
}

extension `Store.Initialization Tests` {
    @Suite
    struct `Store initialization ledgers follow single slot changes` {

        @Test
        func `inserting extends adjacent ranges and opens a second range otherwise`() {
            let tail = Store::Store.Initialization<Int>.linear(count: 2).inserting(2)
            #expect(tail == .linear(count: 3))
            let wrapped = Store::Store.Initialization<Int>.linear(count: 2).inserting(5)
            let expected = Store::Store.Initialization<Int>.two(
                first: Swift.Range<Index<Int>>(start: 5, count: .one),
                second: Swift.Range<Index<Int>>(start: .zero, count: 2)
            )
            #expect(wrapped == expected)
            let joined = wrapped.inserting(4).inserting(3).inserting(2)
            #expect(joined == .linear(count: 6))
        }

        @Test
        func `removing shrinks or splits the range holding the slot`() {
            let ledger = Store::Store.Initialization<Int>.linear(count: 4)
            let head = ledger.removing(.zero)
            #expect(head == .one(Swift.Range<Index<Int>>(start: 1, count: 3)))
            let split = ledger.removing(1)
            let expected = Store::Store.Initialization<Int>.two(
                first: Swift.Range<Index<Int>>(start: .zero, count: .one),
                second: Swift.Range<Index<Int>>(start: 2, count: 2)
            )
            #expect(split == expected)
            #expect(split.contains(.zero))
            #expect(!split.contains(1))
            let drained = split.removing(.zero).removing(2).removing(3)
            #expect(drained == .empty)
        }

        @Test
        func `removing from either span of a wrapped ledger keeps the other span in its place`() {
            let low = Swift.Range<Index<Int>>(start: .zero, count: 2)
            let high = Swift.Range<Index<Int>>(start: 4, count: 2)
            let ledger = Store::Store.Initialization<Int>.two(first: low, second: high)
            #expect(
                ledger.removing(.zero)
                    == .two(first: Swift.Range<Index<Int>>(start: 1, count: .one), second: high)
            )
            #expect(
                ledger.removing(4)
                    == .two(first: low, second: Swift.Range<Index<Int>>(start: 5, count: .one))
            )
        }

        @Test
        func `removing the middle of a span splits it when the other span is empty`() {
            let none = Swift.Range<Index<Int>>(start: .zero, count: .zero)
            let ledger = Store::Store.Initialization<Int>.two(
                first: none,
                second: Swift.Range<Index<Int>>(start: 4, count: 3)
            )
            #expect(
                ledger.removing(5)
                    == .two(
                        first: Swift.Range<Index<Int>>(start: 4, count: .one),
                        second: Swift.Range<Index<Int>>(start: 6, count: .one)
                    )
            )
        }

        @Test
        func `.two is empty only when both spans are`() {
            let none = Swift.Range<Index<Int>>(start: .zero, count: .zero)
            let some = Swift.Range<Index<Int>>(start: 4, count: 2)
            #expect(!Store::Store.Initialization<Int>.two(first: none, second: some).isEmpty)
            #expect(Store::Store.Initialization<Int>.two(first: none, second: none).isEmpty)
        }

        @Test(.timeLimit(.minutes(1)))
        func `inserting a slot that is already initialized traps`() async {
            await #expect(processExitsWith: .failure) {
                _ = Store::Store.Initialization<Int>.linear(count: 2).inserting(1)
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `inserting a slot that needs a third range traps`() async {
            await #expect(processExitsWith: .failure) {
                let ledger = Store::Store.Initialization<Int>.two(
                    first: Swift.Range<Index<Int>>(start: 6, count: .one),
                    second: Swift.Range<Index<Int>>(start: .zero, count: .one)
                )
                _ = ledger.inserting(3)
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `removing a slot that is vacant traps`() async {
            await #expect(processExitsWith: .failure) {
                _ = Store::Store.Initialization<Int>.linear(count: 2).removing(2)
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `removing a slot that needs a third range traps`() async {
            await #expect(processExitsWith: .failure) {
                let ledger = Store::Store.Initialization<Int>.two(
                    first: Swift.Range<Index<Int>>(start: 6, count: .one),
                    second: Swift.Range<Index<Int>>(start: .zero, count: 3)
                )
                _ = ledger.removing(1)
            }
        }
    }
}
