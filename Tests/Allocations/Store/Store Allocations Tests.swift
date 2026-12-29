#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Store
    import Testing

    extension Allocations {
        typealias StoreInline = Store::Store.Inline<Swift.Int, 4>
        typealias StoreSplit = Store::Store.Split<StoreInline, StoreInline>

        static var storeFirst: Index<Swift.Int> { .zero }
        static var storeSecond: Index<Swift.Int> { Index<Swift.Int>(_unchecked: Ordinal(UInt(1))) }
        static var storeThird: Index<Swift.Int> { Index<Swift.Int>(_unchecked: Ordinal(UInt(2))) }
        static var storeCount: Index<Swift.Int>.Count { Index<Swift.Int>.Count(UInt(2)) }
        static var storeInitialization: Store::Store.Initialization<Swift.Int> { .linear(count: Self.storeCount) }

        static func storeFilled() -> StoreInline {
            var store = StoreInline()
            store.initialize(at: Self.storeFirst, to: 1)
            store.initialize(at: Self.storeSecond, to: 2)
            return store
        }

        static func storeSplit() -> StoreSplit {
            StoreSplit(lanes: Self.storeFilled(), elements: Self.storeFilled())
        }
        @Test
        func `Store.Inline.init() makes no allocation`() {
            Self.record("Store::Store.Inline.init()", expected: 0) {
                let store = StoreInline()
                Benchmark.consume(store.isEmpty)
            }
        }

        @Test
        func `Store.Inline.capacity makes no allocation`() {
            Self.record("Store::Store.Inline.capacity", expected: 0) {
                let store = StoreInline()
                Benchmark.consume(store.capacity)
            }
        }

        @Test
        func `Store.Inline.count makes no allocation`() {
            Self.record("Store::Store.Inline.count", expected: 0) {
                let store = Self.storeFilled()
                Benchmark.consume(store.count)
            }
        }

        @Test
        func `Store.Inline.isEmpty makes no allocation`() {
            Self.record("Store::Store.Inline.isEmpty", expected: 0) {
                let store = Self.storeFilled()
                Benchmark.consume(store.isEmpty)
            }
        }

        @Test
        func `Store.Inline.initialization makes no allocation`() {
            Self.record("Store::Store.Inline.initialization", expected: 0) {
                let store = Self.storeFilled()
                Benchmark.consume(store.initialization)
            }
        }

        @Test
        func `Store.Inline.initialize(at:to:) makes no allocation`() {
            Self.record("Store::Store.Inline.initialize(at:to:)", expected: 0) {
                var store = StoreInline()
                store.initialize(at: Self.storeThird, to: 3)
                Benchmark.consume(store.count)
            }
        }

        @Test
        func `Store.Inline.move(at:) makes no allocation`() {
            Self.record("Store::Store.Inline.move(at:)", expected: 0) {
                var store = Self.storeFilled()
                Benchmark.consume(store.move(at: Self.storeSecond))
            }
        }

        @Test
        func `Store.Inline.subscript(_:) makes no allocation`() {
            Self.record("Store::Store.Inline.subscript(_:)", expected: 0) {
                let store = Self.storeFilled()
                Benchmark.consume(store[Self.storeSecond])
            }
        }

        @Test
        func `Store.Inline.swapAt(_:_:) makes no allocation`() {
            Self.record("Store::Store.Inline.swapAt(_:_:)", expected: 0) {
                var store = Self.storeFilled()
                store.swapAt(Self.storeFirst, Self.storeSecond)
                Benchmark.consume(store[Self.storeFirst])
            }
        }
        @Test
        func `Store.Split.init(lanes:elements:) makes no allocation`() {
            Self.record("Store::Store.Split.init(lanes:elements:)", expected: 0) {
                let split = StoreSplit(lanes: StoreInline(), elements: StoreInline())
                Benchmark.consume(split.capacity)
            }
        }

        @Test
        func `Store.Split.capacity makes no allocation`() {
            Self.record("Store::Store.Split.capacity", expected: 0) {
                let split = Self.storeSplit()
                Benchmark.consume(split.capacity)
            }
        }

        @Test
        func `Store.Split.lanes makes no allocation`() {
            Self.record("Store::Store.Split.lanes", expected: 0) {
                let split = Self.storeSplit()
                Benchmark.consume(split.lanes.count)
            }
        }

        @Test
        func `Store.Split.elements makes no allocation`() {
            Self.record("Store::Store.Split.elements", expected: 0) {
                let split = Self.storeSplit()
                Benchmark.consume(split.elements.count)
            }
        }

        @Test
        func `Store.Split.subscript(_:) makes no allocation`() {
            Self.record("Store::Store.Split.subscript(_:)", expected: 0) {
                let split = Self.storeSplit()
                Benchmark.consume(split[Self.storeFirst])
            }
        }

        @Test
        func `Store.Split.initialize(at:to:) makes no allocation`() {
            Self.record("Store::Store.Split.initialize(at:to:)", expected: 0) {
                var split = Self.storeSplit()
                split.initialize(at: Self.storeThird, to: 3)
                Benchmark.consume(split[Self.storeThird])
            }
        }

        @Test
        func `Store.Split.move(at:) makes no allocation`() {
            Self.record("Store::Store.Split.move(at:)", expected: 0) {
                var split = Self.storeSplit()
                Benchmark.consume(split.move(at: Self.storeSecond))
            }
        }

        @Test
        func `Store.Split.swapAt(_:_:) makes no allocation`() {
            Self.record("Store::Store.Split.swapAt(_:_:)", expected: 0) {
                var split = Self.storeSplit()
                split.swapAt(Self.storeFirst, Self.storeSecond)
                Benchmark.consume(split[Self.storeFirst])
            }
        }

        @Test
        func `Store.Split.unshare() makes no allocation`() {
            Self.record("Store::Store.Split.unshare()", expected: 0) {
                var split = Self.storeSplit()
                split.unshare()
                Benchmark.consume(split.capacity)
            }
        }
        @Test
        func `__StoreProtocol.copy(to:count:) makes no allocation`() {
            Self.record("__StoreProtocol.copy(to:count:)", expected: 0) {
                let store = Self.storeFilled()
                var destination = StoreInline()
                store.copy(to: &destination, count: Self.storeCount)
                Benchmark.consume(destination.count)
            }
        }

        @Test
        func `__StoreProtocol.deinitialize(at:) makes no allocation`() {
            Self.record("__StoreProtocol.deinitialize(at:)", expected: 0) {
                var store = Self.storeFilled()
                store.deinitialize(at: Self.storeSecond)
                Benchmark.consume(store.count)
            }
        }

        @Test
        func `__StoreProtocol.deinitialize(range:) makes no allocation`() {
            Self.record("__StoreProtocol.deinitialize(range:)", expected: 0) {
                var store = Self.storeFilled()
                store.deinitialize(range: Self.storeFirst..<Self.storeThird)
                Benchmark.consume(store.count)
            }
        }

        @Test
        func `__StoreProtocol.fill(range:with:) makes no allocation`() {
            Self.record("__StoreProtocol.fill(range:with:)", expected: 0) {
                var store = StoreInline()
                store.fill(range: Self.storeFirst..<Self.storeThird, with: 7)
                Benchmark.consume(store.count)
            }
        }

        @Test
        func `__StoreProtocol.move(from:to:) makes no allocation`() {
            Self.record("__StoreProtocol.move(from:to:)", expected: 0) {
                var store = Self.storeFilled()
                store.move(from: Self.storeSecond, to: Self.storeThird)
                Benchmark.consume(store[Self.storeThird])
            }
        }

        @Test
        func `__StoreProtocol.subscript(_:below:) makes no allocation`() {
            Self.record("__StoreProtocol.subscript(_:below:)", expected: 0) {
                let store = Self.storeFilled()
                Benchmark.consume(unsafe store[Self.storeSecond, below: Self.storeCount])
            }
        }

        @Test
        func `__StoreProtocol.swapAt(_:_:below:) makes no allocation`() {
            Self.record("__StoreProtocol.swapAt(_:_:below:)", expected: 0) {
                var store = Self.storeFilled()
                unsafe store.swapAt(Self.storeFirst, Self.storeSecond, below: Self.storeCount)
                Benchmark.consume(store[Self.storeFirst])
            }
        }

        @Test
        func `__StoreProtocol.moveInitialize(from:to:count:) makes no allocation`() {
            Self.record("__StoreProtocol.moveInitialize(from:to:count:)", expected: 0) {
                var store = Self.storeFilled()
                store.moveInitialize(from: Self.storeFirst, to: Self.storeThird, count: Self.storeCount)
                Benchmark.consume(store.count)
            }
        }

        @Test
        func `__StoreProtocol.swapAt(_:_:) makes no allocation`() {
            Self.record("__StoreProtocol.swapAt(_:_:)", expected: 0) {
                var split = Self.storeSplit()
                split.elements.swapAt(Self.storeFirst, Self.storeSecond)
                Benchmark.consume(split[Self.storeFirst])
            }
        }

        @Test
        func `__StoreProtocol.unshare() makes no allocation`() {
            Self.record("__StoreProtocol.unshare()", expected: 0) {
                var store = Self.storeFilled()
                store.unshare()
                Benchmark.consume(store.count)
            }
        }
        @Test
        func `__StoreLedgeredProtocol.clear() makes no allocation`() {
            Self.record("__StoreLedgeredProtocol.clear()", expected: 0) {
                var store = Self.storeFilled()
                store.clear()
                Benchmark.consume(store.isEmpty)
            }
        }

        @Test
        func `__StoreLedgeredProtocol.removeAll() makes no allocation`() {
            Self.record("__StoreLedgeredProtocol.removeAll()", expected: 0) {
                var store = Self.storeFilled()
                store.removeAll()
                Benchmark.consume(store.isEmpty)
            }
        }

        @Test
        func `__StoreLedgeredProtocol.contains(_:) makes no allocation`() {
            Self.record("__StoreLedgeredProtocol.contains(_:)", expected: 0) {
                let store = Self.storeFilled()
                Benchmark.consume(store.contains(2))
            }
        }

        @Test
        func `__StoreLedgeredProtocol.contains(where:) makes no allocation`() {
            Self.record("__StoreLedgeredProtocol.contains(where:)", expected: 0) {
                let store = Self.storeFilled()
                Benchmark.consume(store.contains { $0 > 1 })
            }
        }

        @Test
        func `__StoreLedgeredProtocol.copy(to:) makes no allocation`() {
            Self.record("__StoreLedgeredProtocol.copy(to:)", expected: 0) {
                let store = Self.storeFilled()
                var destination = StoreInline()
                store.copy(to: &destination)
                Benchmark.consume(destination.count)
            }
        }

        @Test
        func `__StoreLedgeredProtocol.fill(with:) makes no allocation`() {
            Self.record("__StoreLedgeredProtocol.fill(with:)", expected: 0) {
                var store = StoreInline()
                store.fill(with: 7)
                Benchmark.consume(store.count)
            }
        }

        @Test
        func `__StoreLedgeredProtocol.forEach(_:) makes no allocation`() {
            Self.record("__StoreLedgeredProtocol.forEach(_:)", expected: 0) {
                let store = Self.storeFilled()
                store.forEach { Benchmark.consume($0) }
            }
        }

        @Test
        func `__StoreLedgeredProtocol.reduce(into:_:) makes no allocation`() {
            Self.record("__StoreLedgeredProtocol.reduce(into:_:)", expected: 0) {
                let store = Self.storeFilled()
                Benchmark.consume(store.reduce(into: 0) { $0 += $1 })
            }
        }
        @Test
        func `Store.Initialization.linear(count:) makes no allocation`() {
            Self.record("Store::Store.Initialization.linear(count:)", expected: 0) {
                Benchmark.consume(Store::Store.Initialization<Swift.Int>.linear(count: Self.storeCount))
            }
        }

        @Test
        func `Store.Initialization.contains(_:) makes no allocation`() {
            Self.record("Store::Store.Initialization.contains(_:)", expected: 0) {
                Benchmark.consume(Self.storeInitialization.contains(Self.storeSecond))
            }
        }

        @Test
        func `Store.Initialization.inserting(_:) makes no allocation`() {
            Self.record("Store::Store.Initialization.inserting(_:)", expected: 0) {
                do { Benchmark.consume(try Self.storeInitialization.inserting(Self.storeThird)) } catch { Issue.record("The ledger refused the slot") }
            }
        }

        @Test
        func `Store.Initialization.removing(_:) makes no allocation`() {
            Self.record("Store::Store.Initialization.removing(_:)", expected: 0) {
                do { Benchmark.consume(try Self.storeInitialization.removing(Self.storeSecond)) } catch { Issue.record("The ledger refused the slot") }
            }
        }

        @Test
        func `Store.Generational.Handle.init(index:generation:) makes no allocation`() {
            Self.record("Store::Store.Generational.Handle.init(index:generation:)", expected: 0) {
                Benchmark.consume(Store::Store.Generational.Handle(index: Ordinal(UInt(1)), generation: Cardinal(UInt(2))))
            }
        }
    }
#endif
