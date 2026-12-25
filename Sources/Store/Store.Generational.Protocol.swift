extension Store.Generational {

    public protocol `Protocol`: ~Copyable {

        associatedtype Element: ~Copyable

        mutating func unshare()

        mutating func insert(_ element: consuming Element) -> Store.Generational.Handle

        mutating func remove(_ handle: Store.Generational.Handle) -> Element?

        subscript(_ handle: Store.Generational.Handle) -> Element { get set }
    }
}
