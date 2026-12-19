extension IETF.RFC.`768` {

    @frozen public struct Port: RawRepresentable, Hashable, Sendable {
        public let rawValue: UInt16

        public init(rawValue: UInt16) {
            self.rawValue = rawValue
        }

        public init(_ value: UInt16) {
            self.init(rawValue: value)
        }
    }
}

extension IETF.RFC.`768`.Port {

    public static let ftpData = Self(rawValue: 20)

    public static let ftp = Self(rawValue: 21)

    public static let ssh = Self(rawValue: 22)

    public static let telnet = Self(rawValue: 23)

    public static let smtp = Self(rawValue: 25)

    public static let dns = Self(rawValue: 53)

    public static let dhcp = Self(rawValue: 67)

    public static let tftp = Self(rawValue: 69)

    public static let http = Self(rawValue: 80)

    public static let ntp = Self(rawValue: 123)

    public static let snmp = Self(rawValue: 161)

    public static let https = Self(rawValue: 443)

    public static let syslog = Self(rawValue: 514)
}

extension IETF.RFC.`768`.Port {

    public init(bigEndian: UInt16) {
        self.init(rawValue: UInt16(bigEndian: bigEndian))
    }

    public var bigEndian: UInt16 {
        rawValue.bigEndian
    }
}

extension IETF.RFC.`768`.Port {

    public var isWellKnown: Bool { rawValue < 1024 }

    public var isRegistered: Bool { rawValue >= 1024 && rawValue < 49152 }

    public var isDynamic: Bool { rawValue >= 49152 }
}

extension IETF.RFC.`768`.Port: ExpressibleByIntegerLiteral {
    public init(integerLiteral value: UInt16) {
        self.init(value)
    }
}

extension IETF.RFC.`768`.Port: CustomStringConvertible {
    public var description: String {
        String(rawValue)
    }
}
