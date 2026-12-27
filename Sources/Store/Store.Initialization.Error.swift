extension Store::Store.Initialization where Element: ~Copyable & ~Escapable {

    @frozen
    public enum Error: Swift.Error, Hashable {

        case initialized

        case vacant

        case fragmented

        case unrepresentable
    }
}
