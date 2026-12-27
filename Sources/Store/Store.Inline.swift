import Difference
import Index
import Ordinal

extension Store::Store {

    @frozen
    public struct Inline<Element: ~Copyable, let n: Int>: ~Copyable {

        @usableFromInline
        internal var _deinitWorkaround: AnyObject? = nil

        @usableFromInline
        internal var _initialization: Store::Store.Initialization<Element>

        @usableFromInline
        internal var _storage: _Raw

        @inlinable
        public init() {
            self._deinitWorkaround = nil
            self._initialization = .empty
            self._storage = _Raw()
        }

        deinit {
            _initialization.forEach { range in
                let base = unsafe UnsafeMutablePointer(mutating: _readBase())
                unsafe (base + Int(bitPattern: range.lowerBound))
                    .deinitialize(count: Int(bitPattern: range.count))
            }
        }
    }
}
