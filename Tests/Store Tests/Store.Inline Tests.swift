import Cardinal
import Index
import Ordinal
import Store
import Tagged
import Testing

private final class Log {
    private(set) var destroyed: [Int] = []

    func destroy(_ id: Int) { destroyed.append(id) }
}

private final class Item {
    let id: Int
    var value: Int
    let log: Log

    init(_ id: Int, value: Int = 0, log: Log) {
        self.id = id
        self.value = value
        self.log = log
    }

    deinit { log.destroy(id) }
}

extension Item {
    func bump() { value += 1 }
}

enum `Store.Inline Tests` {}

extension `Store.Inline Tests` {
    @Suite
    struct `Inline stores preserve element mutation transfer and single destruction` {

        @Test
        func `create reports capacity empty`() {
            let s = Store::Store.Inline<Int, 4>()
            let cap = s.capacity
            let empty = s.isEmpty
            #expect(cap == Index<Int>.Count(4))
            #expect(empty)
        }

        @Test
        func `a negative number of slots is a store without slots`() {
            let s = Store::Store.Inline<Int, -1>()
            let capacity = s.capacity
            #expect(capacity == .zero)
        }

        @Test
        func `Inline storage preserves a mutated value through transfer and destroys it once`() {
            let log = Log()
            var s = Store::Store.Inline<Item, 4>()
            s.initialize(at: 0, to: Item(7, value: 70, log: log))
            let v0 = s[0].value
            #expect(v0 == 70)
            s[0].bump()
            let v0b = s[0].value
            #expect(v0b == 71)
            let cnt = s.count
            #expect(cnt == Index<Item>.Count(1))
            let moved = s.move(at: 0)
            let mv = moved.value
            let dEmpty = log.destroyed.isEmpty
            #expect(mv == 71)
            #expect(dEmpty)
            _ = consume moved
            let dAfter = log.destroyed
            #expect(dAfter == [7])
        }

        @Test
        func `teardown destroys live prefix once`() {
            let log = Log()
            do {
                var s = Store::Store.Inline<Item, 8>()
                s.initialize(at: 0, to: Item(1, log: log))
                s.initialize(at: 1, to: Item(2, log: log))
                s.initialize(at: 2, to: Item(3, log: log))
            }
            let ds = log.destroyed.sorted()
            #expect(ds == [1, 2, 3])
        }

        @Test
        func
            `move at every slot round trips without leaking or double freeing (F-001 pointer-escape regression)`()
        {

            let log = Log()
            var s = Store::Store.Inline<Item, 4>()
            s.initialize(at: 0, to: Item(101, log: log))
            s.initialize(at: 1, to: Item(102, log: log))
            s.initialize(at: 2, to: Item(103, log: log))
            s.initialize(at: 3, to: Item(104, log: log))

            let m3 = s.move(at: 3)
            let m0 = s.move(at: 0)
            let m2 = s.move(at: 2)
            let m1 = s.move(at: 1)
            let ids = [m3.id, m0.id, m2.id, m1.id]
            #expect(ids == [104, 101, 103, 102])
            let emptyBeforeDrop = log.destroyed.isEmpty
            #expect(emptyBeforeDrop)
            _ = consume m3
            _ = consume m0
            _ = consume m2
            _ = consume m1
            let destroyedAfterConsume = log.destroyed.sorted()
            #expect(destroyedAfterConsume == [101, 102, 103, 104])
            let cnt = s.count
            #expect(cnt == .zero)
        }

        @Test
        func `non-tail initialize records the initialized slot so teardown destroys only it (#6)`() {
            let log = Log()
            do {
                var s = Store::Store.Inline<Item, 4>()
                s.initialize(at: 2, to: Item(3, log: log))
                let ledger = s.initialization
                #expect(ledger == .one(Swift.Range<Index<Item>>(start: 2, clamping: .one)))
            }
            let ds = log.destroyed.sorted()
            #expect(ds == [3])
        }

        @Test
        func `non-tail move vacates exactly that slot so teardown destroys the rest once (#6)`() {
            let log = Log()
            do {
                var s = Store::Store.Inline<Item, 4>()
                s.initialize(at: 0, to: Item(1, log: log))
                s.initialize(at: 1, to: Item(2, log: log))
                s.initialize(at: 2, to: Item(3, log: log))
                let moved = s.move(at: 0)
                let movedID = moved.id
                #expect(movedID == 1)
                _ = consume moved
                let ledger = s.initialization
                #expect(ledger == .one(Swift.Range<Index<Item>>(start: 1, clamping: 2)))
                s.deinitialize(at: 1)
            }
            let ds = log.destroyed.sorted()
            #expect(ds == [1, 2, 3])
        }

        @Test
        func `wrapped initialization keeps two ranges and teardown destroys both once (#6)`() {
            let log = Log()
            do {
                var s = Store::Store.Inline<Item, 4>()
                s.initialize(at: 0, to: Item(1, log: log))
                s.initialize(at: 3, to: Item(4, log: log))
                let ledger = s.initialization
                #expect(
                    ledger
                        == .two(
                            first: Swift.Range<Index<Item>>(start: 3, clamping: .one),
                            second: Swift.Range<Index<Item>>(start: 0, clamping: .one)
                        )
                )
            }
            let ds = log.destroyed.sorted()
            #expect(ds == [1, 4])
        }

        @Test
        func `swapAt exchanges elements in place without changing the ledger (#6)`() {
            let log = Log()
            do {
                var s = Store::Store.Inline<Item, 8>()
                s.initialize(at: 0, to: Item(0, log: log))
                s.initialize(at: 1, to: Item(1, log: log))
                s.initialize(at: 2, to: Item(2, log: log))
                s.initialize(at: 3, to: Item(3, log: log))
                s.initialize(at: 4, to: Item(4, log: log))
                s.initialize(at: 5, to: Item(5, log: log))
                s.swapAt(1, 4)
                let ids = [s[1].id, s[4].id]
                #expect(ids == [4, 1])
                let count = s.count
                #expect(count == Index<Item>.Count(6))
            }
            let ds = log.destroyed.sorted()
            #expect(ds == [0, 1, 2, 3, 4, 5])
        }

        @Test
        func `whole-store defaults visit and clear only the ledger's slots (#6)`() {
            let log = Log()
            var s = Store::Store.Inline<Item, 4>()
            s.initialize(at: 1, to: Item(2, log: log))
            s.initialize(at: 2, to: Item(3, log: log))
            var visited: [Int] = []
            s.forEach { visited.append($0.id) }
            let sum = s.reduce(into: 0) { $0 += $1.id }
            let found = s.contains { $0.id == 3 }
            #expect(visited == [2, 3])
            #expect(sum == 5)
            #expect(found)
            s.clear()
            let empty = s.isEmpty
            let ds = log.destroyed.sorted()
            #expect(empty)
            #expect(ds == [2, 3])

            var ints = Store::Store.Inline<Int, 3>()
            ints.fill(with: 7)
            var copied = Store::Store.Inline<Int, 3>()
            ints.copy(to: &copied)
            let total = copied.reduce(into: 0) { $0 += $1 }
            #expect(total == 21)
        }

        @Test(.timeLimit(.minutes(1)))
        func `initializing a slot that is already initialized traps`() async {
            await #expect(processExitsWith: .failure) {
                var s = Store::Store.Inline<Int, 4>()
                s.initialize(at: 1, to: 1)
                s.initialize(at: 1, to: 2)
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `initializing a slot that needs a third range traps`() async {
            await #expect(processExitsWith: .failure) {
                var s = Store::Store.Inline<Int, 8>()
                s.initialize(at: 0, to: 0)
                s.initialize(at: 6, to: 6)
                s.initialize(at: 3, to: 3)
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `moving a vacant slot traps`() async {
            await #expect(processExitsWith: .failure) {
                var s = Store::Store.Inline<Int, 4>()
                s.initialize(at: 0, to: 0)
                _ = s.move(at: 1)
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `swapping with a vacant slot traps`() async {
            await #expect(processExitsWith: .failure) {
                var s = Store::Store.Inline<Int, 4>()
                s.initialize(at: 0, to: 0)
                s.swapAt(0, 2)
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `the slot at the capacity cannot be initialized read or written`() async {
            await #expect(processExitsWith: .failure) {
                var s = Store::Store.Inline<Int, 4>()
                s.initialize(at: 4, to: 0)
            }
            await #expect(processExitsWith: .failure) {
                let s = Store::Store.Inline<Int, 4>()
                _ = s[4]
            }
            await #expect(processExitsWith: .failure) {
                var s = Store::Store.Inline<Int, 4>()
                s[4] = 0
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `a run that passes the capacity or meets an initialized or vacant slot stops`() async {
            await #expect(processExitsWith: .failure) {
                var s = Store::Store.Inline<Int, 4>()
                s.fill(range: 0..<5, with: 7)
            }
            await #expect(processExitsWith: .failure) {
                var s = Store::Store.Inline<Int, 4>()
                s.fill(range: 0..<2, with: 7)
                s.deinitialize(range: 0..<3)
            }
            await #expect(processExitsWith: .failure) {
                var s = Store::Store.Inline<Int, 4>()
                s.fill(range: 0..<2, with: 7)
                s.move(from: 0, to: 1)
            }
            await #expect(processExitsWith: .failure) {
                var s = Store::Store.Inline<Int, 4>()
                s.fill(with: 7)
                s.moveInitialize(from: 0, to: 1, count: 4)
            }
            await #expect(processExitsWith: .failure) {
                var s = Store::Store.Inline<Int, 4>()
                s.fill(range: 1..<4, with: 7)
                s.moveInitialize(from: 1, to: 0, count: 4)
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `copying past either capacity or onto an initialized slot stops`() async {
            await #expect(processExitsWith: .failure) {
                var source = Store::Store.Inline<Int, 4>()
                source.fill(with: 7)
                var destination = Store::Store.Inline<Int, 8>()
                source.copy(to: &destination, count: 5)
            }
            await #expect(processExitsWith: .failure) {
                var source = Store::Store.Inline<Int, 4>()
                source.fill(with: 7)
                var destination = Store::Store.Inline<Int, 3>()
                source.copy(to: &destination)
            }
            await #expect(processExitsWith: .failure) {
                var source = Store::Store.Inline<Int, 4>()
                source.fill(with: 7)
                var destination = Store::Store.Inline<Int, 4>()
                destination.initialize(at: 3, to: 1)
                source.copy(to: &destination)
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `a ledger that reaches past the capacity is refused`() async {
            await #expect(processExitsWith: .failure) {
                var s = Store::Store.Inline<Int, 4>()
                s.initialization = .one(4..<5)
            }
        }

        @Test
        func `a ledger may reach the capacity and hold a span of nothing`() {
            let log = Log()
            do {
                var s = Store::Store.Inline<Item, 4>()
                s.initialize(at: 3, to: Item(3, log: log))
                s.initialization = .two(first: 0..<0, second: 3..<4)
            }
            #expect(log.destroyed == [3])
        }

        @Test
        func `an owner may overwrite the ledger with a shape it knows to be true`() {
            var s = Store::Store.Inline<Int, 4>()
            s.initialize(at: 0, to: 10)
            s.initialize(at: 1, to: 20)
            s.initialize(at: 2, to: 30)
            let rotated = Store::Store.Initialization<Int>.two(
                first: Swift.Range<Index<Int>>(start: 1, clamping: 2),
                second: Swift.Range<Index<Int>>(start: .zero, clamping: .one)
            )
            s.initialization = rotated
            var visited: [Int] = []
            s.forEach { visited.append($0) }
            let ledger = s.initialization
            #expect(ledger == rotated)
            #expect(visited == [20, 30, 10])
        }

        @Test
        func `move only elements ride the seam`() {

            let log = Log()
            do {
                var s = Store::Store.Inline<MoveOnly, 4>()
                s.initialize(at: 0, to: MoveOnly(id: 1, log: log))
                s.initialize(at: 1, to: MoveOnly(id: 2, log: log))
                let borrowedID = s[0].id
                #expect(borrowedID == 1)
                let cnt = s.count
                #expect(cnt == Index<MoveOnly>.Count(2))
                let moved = s.move(at: 1)
                let movedID = moved.id
                #expect(movedID == 2)
                _ = consume moved
                let mid = log.destroyed.sorted()
                #expect(mid == [2])
            }
            let ds = log.destroyed.sorted()
            #expect(ds == [1, 2])
        }
    }
}

private struct MoveOnly: ~Copyable {
    let id: Int
    let log: Log

    deinit { log.destroy(id) }
}
