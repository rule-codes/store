extension Store::Store.Inline where Element: ~Copyable {

    @_rawLayout(likeArrayOf: Element, count: n)
    @usableFromInline
    internal struct _Raw: ~Copyable {
        @usableFromInline
        internal init() {}
    }
}
