extension IETF.RFC.`768`.Header {

    @frozen public enum Error: Swift::Error, Equatable {

        case source(_ underlying: IETF.RFC.`768`.Port.Error)

        case destination(_ underlying: IETF.RFC.`768`.Port.Error)

        case length(_ underlying: IETF.RFC.`768`.Length.Error)

        case checksum(_ underlying: IETF.RFC.`768`.Checksum.Error)
    }
}

extension IETF.RFC.`768`.Header.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .source(let error):
            return "Invalid source port: \(error)"

        case .destination(let error):
            return "Invalid destination port: \(error)"

        case .length(let error):
            return "Invalid length: \(error)"

        case .checksum(let error):
            return "Invalid checksum: \(error)"
        }
    }
}

extension IETF.RFC.`768`.Header.Error: Swift.Hashable {}
