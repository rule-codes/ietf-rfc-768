internal import Byte
public import IETF_RFC_768

extension IETF.RFC.`768`.Datagram {

    @_disfavoredOverload
    public init(header: IETF.RFC.`768`.Header, data: [UInt8]) throws(IETF.RFC.`768`.Datagram.Error) {
        try self.init(header: header, data: data.map(Byte.init(bitPattern:)))
    }

    @_disfavoredOverload
    public init(
        source: IETF.RFC.`768`.Port,
        destination: IETF.RFC.`768`.Port,
        data: [UInt8],
        checksum: IETF.RFC.`768`.Checksum = .zero
    ) throws(IETF.RFC.`768`.Datagram.Error) {
        try self.init(
            source: source,
            destination: destination,
            data: data.map(Byte.init(bitPattern:)),
            checksum: checksum
        )
    }
}
