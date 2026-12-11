extension IETF.RFC.`768`.Checksum {

    @frozen public enum Error: Swift::Error, Sendable, Equatable {

        case empty

        case insufficientBytes
    }
}

extension IETF.RFC.`768`.Checksum.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .empty:
            return "Checksum bytes cannot be empty"

        case .insufficientBytes:
            return "Checksum requires 2 bytes"
        }
    }
}
