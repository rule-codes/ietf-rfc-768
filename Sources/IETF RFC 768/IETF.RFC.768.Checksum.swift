extension IETF.RFC.`768` {

    @frozen public struct Checksum: RawRepresentable, Hashable, Sendable {
        public let rawValue: UInt16

        public init(rawValue: UInt16) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`768`.Checksum {

    public static let zero = IETF.RFC.`768`.Checksum(rawValue: 0)
}

extension IETF.RFC.`768`.Checksum {

    public var isAbsent: Bool { rawValue == 0 }
}

extension IETF.RFC.`768`.Checksum: CustomStringConvertible {
    public var description: String {
        "0x\(String(rawValue, radix: 16, uppercase: true))"
    }
}
