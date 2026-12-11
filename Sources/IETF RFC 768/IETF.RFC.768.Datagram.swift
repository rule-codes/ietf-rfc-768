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
        let totalLength = IETF.RFC.`768`.headerSize + data.count

        guard totalLength <= Int(UInt16.max) else {
            throw .dataTooLarge(data.count)
        }

        let length: IETF.RFC.`768`.Length
        do throws(IETF.RFC.`768`.Length.Error) {
            length = try IETF.RFC.`768`.Length(UInt16(totalLength))
        } catch {
            throw .length(error)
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
