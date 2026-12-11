extension IETF.RFC.`768` {

    @frozen public struct Length: Hashable, Sendable {
        public let rawValue: UInt16

        public init(rawValue: UInt16) throws(Error) {
            guard rawValue >= IETF.RFC.`768`.minimumLength else {
                throw .tooShort(rawValue)
            }
            self.rawValue = rawValue
        }

        public init(_ value: UInt16) throws(Error) {
            guard value >= IETF.RFC.`768`.minimumLength else {
                throw .tooShort(value)
            }
            self.rawValue = value
        }
    }
}

extension IETF.RFC.`768`.Length {

    public var data: UInt16 {
        rawValue - IETF.RFC.`768`.minimumLength
    }
}

extension IETF.RFC.`768`.Length: CustomStringConvertible {
    public var description: String {
        String(rawValue)
    }
}
