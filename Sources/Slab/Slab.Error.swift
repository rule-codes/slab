extension __Slab where S: ~Copyable {

    public enum Error: Swift::Error, Equatable {

        case full

        case vacant

        case occupied

        case bounds
    }
}
