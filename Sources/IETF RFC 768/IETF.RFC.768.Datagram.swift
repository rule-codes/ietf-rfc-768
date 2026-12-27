public import Byte

extension IETF.RFC.`768` {

    @frozen public struct Datagram: Hashable, Sendable {
        public let header: Header
        public let data: [Byte]

        init(__unchecked: Void, header: Header, data: [Byte]) {
            self.header = header
            self.data = data
        }

        public init(header: Header, data: [Byte]) throws(Error) {
            guard Int(header.length.data) == data.count else {
                throw .lengthMismatch(header: Int(header.length.data), data: data.count)
            }
            self.header = header
            self.data = data
        }
    }
}

extension IETF.RFC.`768`.Datagram {

    public init(
        source: IETF.RFC.`768`.Port,
        destination: IETF.RFC.`768`.Port,
        data: [Byte],
        checksum: IETF.RFC.`768`.Checksum = .zero
    ) throws(Error) {
        guard let size = UInt16(exactly: data.count), let length = IETF.RFC.`768`.Length(data: size) else {
            throw .dataTooLarge(data.count)
        }

        self.init(
            __unchecked: (),
            header: IETF.RFC.`768`.Header(
                source: source,
                destination: destination,
                length: length,
                checksum: checksum
            ),
            data: data
        )
    }
}
