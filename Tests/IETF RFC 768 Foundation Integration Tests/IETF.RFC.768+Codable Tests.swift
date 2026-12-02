import Foundation
import IETF_RFC_768
import IETF_RFC_768_Foundation_Integration
import Testing

enum `IETF.RFC.768+Codable Tests` {}

extension `IETF.RFC.768+Codable Tests` {
    @Suite
    struct `RFC 768 Foundation Integration Tests` {

        @Test
        func `a port codes as its number`() throws {
            let encoded = try JSONEncoder().encode(IETF.RFC.`768`.Port.dns)

            #expect(String(decoding: encoded, as: UTF8.self) == "53")
            #expect(try JSONDecoder().decode(IETF.RFC.`768`.Port.self, from: encoded) == .dns)
        }

        @Test
        func `a checksum codes as its number`() throws {
            let checksum = IETF.RFC.`768`.Checksum(rawValue: 0xABCD)

            let encoded = try JSONEncoder().encode(checksum)

            #expect(try JSONDecoder().decode(IETF.RFC.`768`.Checksum.self, from: encoded) == checksum)
        }

        @Test
        func `a length codes as its number`() throws {
            let length = try IETF.RFC.`768`.Length(20)

            let encoded = try JSONEncoder().encode(length)

            #expect(String(decoding: encoded, as: UTF8.self) == "20")
            #expect(try JSONDecoder().decode(IETF.RFC.`768`.Length.self, from: encoded) == length)
        }

        @Test
        func `a length below the header size fails to decode`() {
            let encoded = Data("7".utf8)

            #expect(throws: DecodingError.self) {
                try JSONDecoder().decode(IETF.RFC.`768`.Length.self, from: encoded)
            }
        }
    }
}
