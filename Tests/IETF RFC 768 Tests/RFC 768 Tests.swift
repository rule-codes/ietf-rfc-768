import Byte
import IETF_RFC_768
import IETF_RFC_791
import Testing

@Suite
struct `IETF.RFC.768 Tests` {
}

extension `IETF.RFC.768 Tests` {
    @Suite struct `Port Tests` {}

    @Suite struct `Length Tests` {}

    @Suite struct `Checksum Tests` {}

    @Suite struct `Header Tests` {}

    @Suite struct `Pseudo Header Tests` {}

    @Suite struct `Datagram Tests` {}

    @Suite struct `Specification Tests` {}
}

func bytes(_ values: UInt8...) -> [Byte] {
    values.map(Byte.init(bitPattern:))
}

extension `IETF.RFC.768 Tests`.`Port Tests` {

    @Test
    func `a port round trips through network byte order`() {
        let port = IETF.RFC.`768`.Port(8080)
        #expect(UInt16(bigEndian: port.bigEndian) == 8080)
        #expect(IETF.RFC.`768`.Port(bigEndian: port.bigEndian) == port)
    }

    @Test
    func `a port is its sixteen-bit number`() {
        let port = IETF.RFC.`768`.Port(8080)
        #expect(port.rawValue == 8080)
        #expect(port.description == "8080")
    }

    @Test
    func `a port literal reads as its number`() {
        let port: IETF.RFC.`768`.Port = 8080
        #expect(port == IETF.RFC.`768`.Port(8080))
    }

    @Test(
        arguments: [
            (IETF.RFC.`768`.Port.dns, UInt16(53)),
            (IETF.RFC.`768`.Port.dhcp, 67),
            (IETF.RFC.`768`.Port.tftp, 69),
            (IETF.RFC.`768`.Port.ntp, 123),
            (IETF.RFC.`768`.Port.snmp, 161),
            (IETF.RFC.`768`.Port.syslog, 514),
        ] as [(IETF.RFC.`768`.Port, UInt16)]
    )
    func `the well-known service ports carry their assigned numbers`(port: IETF.RFC.`768`.Port, number: UInt16) {
        #expect(port.rawValue == number)
        #expect(port.isWellKnown)
    }

    @Test
    func `ports classify as well-known, registered or dynamic`() {
        let wellKnown = IETF.RFC.`768`.Port(80)
        let registered = IETF.RFC.`768`.Port(8080)
        let dynamic = IETF.RFC.`768`.Port(50000)

        #expect(wellKnown.isWellKnown)
        #expect(!wellKnown.isRegistered)
        #expect(!wellKnown.isDynamic)

        #expect(!registered.isWellKnown)
        #expect(registered.isRegistered)
        #expect(!registered.isDynamic)

        #expect(!dynamic.isWellKnown)
        #expect(!dynamic.isRegistered)
        #expect(dynamic.isDynamic)
    }
}

extension `IETF.RFC.768 Tests`.`Length Tests` {

    @Test
    func `a length counts the header and the payload`() throws {
        let length = try IETF.RFC.`768`.Length(20)
        #expect(length.rawValue == 20)
        #expect(length.data == 12)
        #expect(length.description == "20")
    }

    @Test
    func `the minimum length carries no payload`() throws {
        let length = try IETF.RFC.`768`.Length(IETF.RFC.`768`.minimumLength)
        #expect(length.rawValue == 8)
        #expect(length.data == 0)
    }

    @Test
    func `a length below the eight-byte header is refused`() {
        #expect(throws: IETF.RFC.`768`.Length.Error.tooShort(7)) {
            try IETF.RFC.`768`.Length(7)
        }
        #expect(throws: IETF.RFC.`768`.Length.Error.tooShort(0)) {
            try IETF.RFC.`768`.Length(rawValue: 0)
        }
    }
}

extension `IETF.RFC.768 Tests`.`Checksum Tests` {

    @Test
    func `the zero checksum means absent`() {
        #expect(IETF.RFC.`768`.Checksum.zero.rawValue == 0)
        #expect(IETF.RFC.`768`.Checksum.zero.isAbsent)
    }

    @Test
    func `a non-zero checksum is present and reads as hexadecimal`() {
        let checksum = IETF.RFC.`768`.Checksum(rawValue: 0xABCD)
        #expect(!checksum.isAbsent)
        #expect(checksum.description == "0xABCD")
    }
}

extension `IETF.RFC.768 Tests`.`Header Tests` {

    @Test
    func `a header carries its four fields`() throws {
        let header = IETF.RFC.`768`.Header(
            source: .init(12345),
            destination: .dns,
            length: try .init(20),
            checksum: .zero
        )
        #expect(header.source.rawValue == 12345)
        #expect(header.destination == .dns)
        #expect(header.length.rawValue == 20)
        #expect(header.checksum.isAbsent)
    }

    @Test(
        arguments: [
            (.source(.empty), "Invalid source port: Port bytes cannot be empty"),
            (.destination(.insufficientBytes), "Invalid destination port: Port requires 2 bytes"),
            (.length(.tooShort(7)), "Invalid length: Length 7 is less than minimum 8"),
            (.checksum(.insufficientBytes), "Invalid checksum: Checksum requires 2 bytes"),
        ] as [(IETF.RFC.`768`.Header.Error, String)]
    )
    func `a header error names the field and its cause`(error: IETF.RFC.`768`.Header.Error, text: String) {
        #expect(error.description == text)
    }
}

extension `IETF.RFC.768 Tests`.`Pseudo Header Tests` {

    @Test
    func `a pseudo header carries the addresses and length the checksum covers`() throws {
        let pseudoHeader = IETF.RFC.`768`.PseudoHeader(
            source: try .init("192.168.1.1"),
            destination: try .init("192.168.1.2"),
            length: 12
        )
        #expect(pseudoHeader.source == IETF.RFC.`791`.IPv4.Address(rawValue: 0xC0A8_0101))
        #expect(pseudoHeader.destination == IETF.RFC.`791`.IPv4.Address(rawValue: 0xC0A8_0102))
        #expect(pseudoHeader.length == 12)
    }
}

extension `IETF.RFC.768 Tests`.`Datagram Tests` {

    @Test
    func `a datagram measures its own length`() throws {
        let data = bytes(0x01, 0x01, 0x01, 0x01)
        let datagram = try IETF.RFC.`768`.Datagram(
            source: .init(12345),
            destination: .dns,
            data: data
        )
        #expect(datagram.header.source.rawValue == 12345)
        #expect(datagram.header.destination == .dns)
        #expect(datagram.header.length.rawValue == UInt16(IETF.RFC.`768`.headerSize) + 4)
        #expect(datagram.header.length.data == 4)
        #expect(datagram.header.checksum.isAbsent)
        #expect(datagram.data == data)
    }

    @Test
    func `a datagram without a payload is the minimum length`() throws {
        let datagram = try IETF.RFC.`768`.Datagram(source: .dns, destination: .init(12345), data: [])
        #expect(datagram.header.length.rawValue == IETF.RFC.`768`.minimumLength)
        #expect(datagram.data.isEmpty)
    }

    @Test
    func `a datagram keeps the checksum it is given`() throws {
        let datagram = try IETF.RFC.`768`.Datagram(
            source: .init(8080),
            destination: .syslog,
            data: bytes(0xDE, 0xAD),
            checksum: IETF.RFC.`768`.Checksum(rawValue: 0xABCD)
        )
        #expect(datagram.header.checksum.rawValue == 0xABCD)
    }

    @Test
    func `a datagram built from a header keeps that header`() throws {
        let header = IETF.RFC.`768`.Header(
            source: .ntp,
            destination: .init(50000),
            length: try .init(12),
            checksum: .zero
        )
        let datagram = try IETF.RFC.`768`.Datagram(header: header, data: bytes(1, 2, 3, 4))
        #expect(datagram.header == header)
        #expect(datagram.data == bytes(1, 2, 3, 4))
    }

    @Test
    func `a header whose length disagrees with the payload is refused`() throws {
        let header = IETF.RFC.`768`.Header(
            source: .ntp,
            destination: .init(50000),
            length: try .init(12),
            checksum: .zero
        )
        #expect(throws: IETF.RFC.`768`.Datagram.Error.lengthMismatch(header: 4, data: 3)) {
            try IETF.RFC.`768`.Datagram(header: header, data: bytes(1, 2, 3))
        }
        #expect(throws: IETF.RFC.`768`.Datagram.Error.lengthMismatch(header: 4, data: 5)) {
            try IETF.RFC.`768`.Datagram(header: header, data: bytes(1, 2, 3, 4, 5))
        }
    }

    @Test(arguments: [65_528, 65_535, 65_536])
    func `a payload the length field cannot describe is refused`(count: Int) {
        let data = [Byte](repeating: Byte(bitPattern: 0), count: count)
        #expect(throws: IETF.RFC.`768`.Datagram.Error.dataTooLarge(count)) {
            try IETF.RFC.`768`.Datagram(source: .init(1), destination: .init(2), data: data)
        }
    }

    @Test
    func `the largest payload the length field describes is accepted`() throws {
        let data = [Byte](repeating: Byte(bitPattern: 0), count: Int(UInt16.max) - IETF.RFC.`768`.headerSize)
        let datagram = try IETF.RFC.`768`.Datagram(source: .init(1), destination: .init(2), data: data)
        #expect(datagram.header.length.rawValue == UInt16.max)
        #expect(Int(datagram.header.length.data) == data.count)
    }
}

extension `IETF.RFC.768 Tests`.`Specification Tests` {

    @Test
    func `the specification pins the protocol number and the header size`() {
        #expect(IETF.RFC.`768`.protocolNumber == .udp)
        #expect(IETF.RFC.`768`.protocolNumber.rawValue == 17)
        #expect(IETF.RFC.`768`.minimumLength == 8)
        #expect(IETF.RFC.`768`.headerSize == 8)
    }
}
