# store

Use this package when you are writing or consuming the slot-level contract underneath a container: a fixed number of typed slots that the caller initializes, reads, mutates and moves out of one at a time, for Copyable and ~Copyable elements alike.

Class: atom.

## Products

- `Store` (library)
- `Store Test Support` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Store

- `Store` (enum)
- `Store.Direct` (typealias)
- `Store.Generational` (enum)
- `Store.Generational.Handle` (struct)
- `Store.Initialization` (enum)
- `Store.Inline` (struct)
- `Store.Ledgered` (enum)
- `Store.Ledgered.Protocol` (typealias)
- `Store.Protocol` (typealias)
- `Store.Split` (struct)
- `Store.Split.Lane` (typealias)
- `__StoreDirectProtocol` (protocol)

## Laws

- `Store::Store.Laws.clearing(_:)`
- `Store::Store.Laws.copying(_:to:)`
- `Store::Store.Laws.destroying(_:range:make:)`
- `Store::Store.Laws.direct(_:at:and:write:rewrite:)`
- `Store::Store.Laws.filling(_:with:)`
- `Store::Store.Laws.reusable(_:at:write:rewrite:)`
- `Store::Store.Laws.visiting(_:)`
