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
            #expect(ledger == .one(Swift.Range<Index<Int>>(start: .zero, clamping: 3)))
            #expect(!ledger.isEmpty)
            #expect(ledger.count == 3)
        }

        @Test
        func `.two counts both spans`() {
            let first = Swift.Range<Index<Int>>(start: .zero, clamping: 3)
            let second = Swift.Range<Index<Int>>(start: Index<Int>(6), clamping: 2)
            let ledger = Store::Store.Initialization<Int>.two(first: first, second: second)
            #expect(ledger.count == 5)
            #expect(!ledger.isEmpty)
        }

        @Test
        func `.empty is empty`() {
            let ledger = Store::Store.Initialization<Int>.empty
            #expect(ledger.isEmpty)
            #expect(ledger.count == .zero)
            #expect(!ledger.contains(0))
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
            let range = Swift.Range<Index<Int>>(start: Index<Int>(2), clamping: 3)
            let ledger = Store::Store.Initialization<Int>.one(range)
            #expect(!ledger.isPrefixShaped)
        }

        @Test
        func `isPrefixShaped is false for .two (wrapped)`() {
            let first = Swift.Range<Index<Int>>(start: Index<Int>(6), clamping: 2)
            let second = Swift.Range<Index<Int>>(start: .zero, clamping: 3)
            let ledger = Store::Store.Initialization<Int>.two(first: first, second: second)
            #expect(!ledger.isPrefixShaped)
        }

        @Test
        func `forEach visits ranges in order`() {
            let first = Swift.Range<Index<Int>>(start: .zero, clamping: 3)
            let second = Swift.Range<Index<Int>>(start: Index<Int>(6), clamping: 2)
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

            let first = Swift.Range<Index<Int>>(start: Index<Int>(6), clamping: 2)
            let second = Swift.Range<Index<Int>>(start: .zero, clamping: 3)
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
        func `inserting extends adjacent ranges and opens a second range otherwise`() throws {
            let tail = try Store::Store.Initialization<Int>.linear(count: 2).inserting(2)
            #expect(tail == .linear(count: 3))
            let wrapped = try Store::Store.Initialization<Int>.linear(count: 2).inserting(5)
            let expected = Store::Store.Initialization<Int>.two(
                first: Swift.Range<Index<Int>>(start: 5, clamping: .one),
                second: Swift.Range<Index<Int>>(start: .zero, clamping: 2)
            )
            #expect(wrapped == expected)
            let joined = try wrapped.inserting(4).inserting(3).inserting(2)
            #expect(joined == .linear(count: 6))
        }

        @Test
        func `removing shrinks or splits the range holding the slot`() throws {
            let ledger = Store::Store.Initialization<Int>.linear(count: 4)
            let head = try ledger.removing(.zero)
            #expect(head == .one(Swift.Range<Index<Int>>(start: 1, clamping: 3)))
            let split = try ledger.removing(1)
            let expected = Store::Store.Initialization<Int>.two(
                first: Swift.Range<Index<Int>>(start: .zero, clamping: .one),
                second: Swift.Range<Index<Int>>(start: 2, clamping: 2)
            )
            #expect(split == expected)
            #expect(split.contains(.zero))
            #expect(!split.contains(1))
            let drained = try split.removing(.zero).removing(2).removing(3)
            #expect(drained == .empty)
        }

        @Test
        func `removing from either span of a wrapped ledger keeps the other span in its place`() throws {
            let low = Swift.Range<Index<Int>>(start: .zero, clamping: 2)
            let high = Swift.Range<Index<Int>>(start: 4, clamping: 2)
            let ledger = Store::Store.Initialization<Int>.two(first: low, second: high)
            #expect(
                try ledger.removing(.zero)
                    == .two(first: Swift.Range<Index<Int>>(start: 1, clamping: .one), second: high)
            )
            #expect(
                try ledger.removing(4)
                    == .two(first: low, second: Swift.Range<Index<Int>>(start: 5, clamping: .one))
            )
        }

        @Test
        func `removing the middle of a span splits it when the other span is empty`() throws {
            let none = Swift.Range<Index<Int>>(start: .zero, clamping: .zero)
            let ledger = Store::Store.Initialization<Int>.two(
                first: none,
                second: Swift.Range<Index<Int>>(start: 4, clamping: 3)
            )
            #expect(
                try ledger.removing(5)
                    == .two(
                        first: Swift.Range<Index<Int>>(start: 4, clamping: .one),
                        second: Swift.Range<Index<Int>>(start: 6, clamping: .one)
                    )
            )
        }

        @Test
        func `.two is empty only when both spans are`() {
            let none = Swift.Range<Index<Int>>(start: .zero, clamping: .zero)
            let some = Swift.Range<Index<Int>>(start: 4, clamping: 2)
            #expect(!Store::Store.Initialization<Int>.two(first: none, second: some).isEmpty)
            #expect(Store::Store.Initialization<Int>.two(first: none, second: none).isEmpty)
        }

        @Test
        func `inserting the slot between two spans joins them into one`() throws {
            let whole = Store::Store.Initialization<Int>.linear(count: 5)
            let rising = Store::Store.Initialization<Int>.two(first: 0..<2, second: 3..<5)
            let falling = Store::Store.Initialization<Int>.two(first: 3..<5, second: 0..<2)
            #expect(try rising.inserting(2) == whole)
            #expect(try falling.inserting(2) == whole)
        }

        @Test
        func `inserting passes over a span that holds nothing`() throws {
            let single = Store::Store.Initialization<Int>.one(7..<8)
            #expect(try Store::Store.Initialization<Int>.one(4..<4).inserting(7) == single)
            #expect(
                try Store::Store.Initialization<Int>.two(first: 0..<0, second: 6..<7).inserting(7) == .one(6..<8)
            )
            #expect(
                try Store::Store.Initialization<Int>.two(first: 6..<7, second: 0..<0).inserting(7) == .one(6..<8)
            )
        }

        @Test
        func `inserting a slot that is already initialized is refused`() {
            #expect(throws: Store::Store.Initialization<Int>.Error.initialized) {
                try Store::Store.Initialization<Int>.linear(count: 2).inserting(1)
            }
            let ledger = Store::Store.Initialization<Int>.two(first: 6..<7, second: 0..<1)
            #expect(throws: Store::Store.Initialization<Int>.Error.initialized) { try ledger.inserting(6) }
            #expect(throws: Store::Store.Initialization<Int>.Error.initialized) { try ledger.inserting(0) }
        }

        @Test
        func `inserting a slot that needs a third range is refused`() {
            let ledger = Store::Store.Initialization<Int>.two(first: 6..<7, second: 0..<1)
            #expect(throws: Store::Store.Initialization<Int>.Error.fragmented) {
                try ledger.inserting(3)
            }
        }

        @Test
        func `the last position an index can hold is refused because no range contains it`() throws {
            let last = Index<Int>(Ordinal(UInt.max))
            let below = Index<Int>(Ordinal(UInt.max - 1))
            #expect(throws: Store::Store.Initialization<Int>.Error.unrepresentable) {
                try Store::Store.Initialization<Int>.empty.inserting(last)
            }
            #expect(try Store::Store.Initialization<Int>.empty.inserting(below) == .one(below..<last))
            #expect(try Store::Store.Initialization<Int>.one(below..<last).removing(below) == .empty)
        }

        @Test(arguments: [
            Store::Store.Initialization<Int>.empty,
            .linear(count: 2),
            .two(first: 0..<2, second: 4..<5),
        ])
        func `removing a slot that is vacant is refused`(ledger: Store::Store.Initialization<Int>) {
            #expect(throws: Store::Store.Initialization<Int>.Error.vacant) {
                try ledger.removing(2)
            }
        }

        @Test
        func `removing a slot that needs a third range is refused`() {
            let ledger = Store::Store.Initialization<Int>.two(first: 6..<7, second: 0..<3)
            #expect(throws: Store::Store.Initialization<Int>.Error.fragmented) {
                try ledger.removing(1)
            }
        }
    }
}

extension `Store.Initialization Tests` {
    @Suite
    struct `Store initialization ledgers count every slot once` {

        @Test(arguments: [0, 1, 0x5DEE_CE66_D1CE_4E5B, UInt.max / 2, UInt.max - 1, UInt.max])
        func `two spans that meet anywhere below the last position count every slot`(middle: UInt) {
            let middle = Index<Int>(Ordinal(middle))
            let end = Index<Int>(Ordinal(UInt.max))
            let rising = Store::Store.Initialization<Int>.two(first: .zero..<middle, second: middle..<end)
            let falling = Store::Store.Initialization<Int>.two(first: middle..<end, second: .zero..<middle)
            #expect(rising.count == Index<Int>.Count(UInt.max))
            #expect(falling.count == Index<Int>.Count(UInt.max))
        }

        @Test
        func `slots that both spans hold count once`() {
            let end = Index<Int>(Ordinal(UInt.max))
            #expect(Store::Store.Initialization<Int>.two(first: .zero..<end, second: 0..<1).count == .init(UInt.max))
            #expect(Store::Store.Initialization<Int>.two(first: 2..<6, second: 0..<3).count == 6)
            #expect(Store::Store.Initialization<Int>.two(first: 0..<3, second: 2..<6).count == 6)
        }

        @Test
        func `one span that holds nothing is empty`() {
            #expect(Store::Store.Initialization<Int>.one(4..<4).isEmpty)
        }

        @Test
        func `linearize offsets the second span by the first and one span by nothing`() {
            let end = Index<Int>(Ordinal(UInt.max))
            var offsets: [Index<Int>] = []
            Store::Store.Initialization<Int>.empty.linearize { _, offset in offsets.append(offset) }
            #expect(offsets.isEmpty)
            Store::Store.Initialization<Int>.one(3..<5).linearize { _, offset in offsets.append(offset) }
            #expect(offsets == [0])
            Store::Store.Initialization<Int>.two(first: .zero..<end, second: 0..<1)
                .linearize { _, offset in offsets.append(offset) }
            #expect(offsets == [0, 0, end])
        }
    }
}
