extension IETF.RFC.`768`.Length {

    @frozen public enum Error: Swift::Error, Equatable {

        case empty

        case insufficientBytes

        case tooShort(_ value: UInt16)
    }
}

extension IETF.RFC.`768`.Length.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .empty:
            return "Length bytes cannot be empty"

        case .insufficientBytes:
            return "Length requires 2 bytes"

        case .tooShort(let value):
            return "Length \(value) is less than minimum \(IETF.RFC.`768`.minimumLength)"
        }
    }
}

extension IETF.RFC.`768`.Length.Error: Swift.Hashable {}
