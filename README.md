# store

Use this package when you are writing or consuming the slot-level contract underneath a container: a fixed number of typed slots that the caller initializes, reads, mutates and moves out of one at a time, for Copyable and ~Copyable elements alike.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/store", branch: "main")`
- `.product(name: "Store", package: "store")`
- `.product(name: "Store Test Support", package: "store")`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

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
- `Store.Contiguous` (enum)
- `Store.Direct` (typealias)
- `Store.Generational` (enum)
- `Store.Generational.Handle` (struct)
- `Store.Generational.Protocol` (protocol)
- `Store.Initialization` (enum)
- `Store.Initialization.Error` (enum)
- `Store.Inline` (struct)
- `Store.Ledgered` (enum)
- `Store.Ledgered.Protocol` (typealias)
- `Store.Protocol` (typealias)
- `Store.Split` (struct)
- `Store.Split.Lane` (typealias)
- `__StoreDirectProtocol` (protocol)

### Store_Test_Support

- `Store.Laws` (enum)

## Laws

- `Store::Store.Laws.clearing(_:)`
- `Store::Store.Laws.copying(_:to:)`
- `Store::Store.Laws.destroying(_:range:make:)`
- `Store::Store.Laws.direct(_:at:and:write:rewrite:)`
- `Store::Store.Laws.filling(_:with:)`
- `Store::Store.Laws.reusable(_:at:write:rewrite:)`
- `Store::Store.Laws.visiting(_:)`
