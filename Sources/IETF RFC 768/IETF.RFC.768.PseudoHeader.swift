public import IETF_RFC_791

extension IETF.RFC.`768` {

    @frozen public struct PseudoHeader: Hashable, Sendable {

        public let source: IETF.RFC.`791`.IPv4.Address

        public let destination: IETF.RFC.`791`.IPv4.Address

        public let length: UInt16

        public init(
            source: IETF.RFC.`791`.IPv4.Address,
            destination: IETF.RFC.`791`.IPv4.Address,
            length: UInt16
        ) {
            self.source = source
            self.destination = destination
            self.length = length
        }
    }
}
