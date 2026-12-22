extension IETF.RFC.`768`.Datagram {

    @frozen public enum Error: Swift::Error, Equatable {

        case dataTooLarge(_ size: Int)

        case length(_ underlying: IETF.RFC.`768`.Length.Error)

        case header(_ underlying: IETF.RFC.`768`.Header.Error)

        case insufficientData(expected: Int, got: Int)

        case lengthMismatch(header: Int, data: Int)
    }
}

extension IETF.RFC.`768`.Datagram.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .dataTooLarge(let size):
            return "Data too large: \(size) bytes exceeds maximum"

        case .length(let error):
            return "Invalid length: \(error)"

        case .header(let error):
            return "Invalid header: \(error)"

        case .insufficientData(let expected, let got):
            return "Insufficient data: expected \(expected) bytes, got \(got)"

        case .lengthMismatch(let header, let data):
            return "Length mismatch: header describes \(header) payload bytes, got \(data)"
        }
    }
}

extension IETF.RFC.`768`.Datagram.Error: Swift.Hashable {}
