public import Cardinal
public import Ordinal

extension Store::Store.Generational {

    @frozen
    public struct Handle: Hashable, Sendable {

        public let index: Int

        public let generation: Int

        /// A handle to the slot at `index` in its `generation`.
        ///
        /// The typed values are the public surface; the handle stores their bit patterns as `Int`.
        @inlinable
        public init(index: Ordinal, generation: Cardinal) {
            self.index = Int(bitPattern: index)
            self.generation = Int(bitPattern: generation)
        }

        @available(*, deprecated, message: "rewrite: Handle.init(index: Ordinal(UInt(bitPattern: $0)), generation: Cardinal(UInt(bitPattern: $1)))")
        @inlinable
        public init(index: Int, generation: Int) {
            self.init(index: Ordinal(UInt(bitPattern: index)), generation: Cardinal(UInt(bitPattern: generation)))
        }
    }
}
