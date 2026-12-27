#if Coder
    import Binary
    import Byte
    import Coder
    import Cursor
    import Parser
    import IETF_RFC_768
    import IETF_RFC_791
    import Serializer
    import Testing

    extension `IETF.RFC.768 Tests` {
        @Suite struct Coder {}
    }

    extension `IETF.RFC.768 Tests`.Coder {
        @Suite struct `Port Tests` {}

        @Suite struct `Length Tests` {}

        @Suite struct `Checksum Tests` {}

        @Suite struct `Header Tests` {}

        @Suite struct `Pseudo Header Tests` {}

        @Suite struct `Datagram Tests` {}

        @Suite struct `Wire Vector Tests` {}
    }

    extension `IETF.RFC.768 Tests`.Coder.`Port Tests` {

        @Test
        func `reads two network-order bytes and stops`() throws {
            var input = bytes(0x1F, 0x90, 0xFF)[...]
            let port = try IETF.RFC.`768`.Port.coder.parse(&input)
            #expect(port.rawValue == 8080)
            #expect(input == bytes(0xFF)[...])
        }

        @Test
        func `rejects empty input`() {
            var input = bytes()[...]
            #expect(throws: IETF.RFC.`768`.Port.Error.empty) {
                try IETF.RFC.`768`.Port.coder.parse(&input)
            }
        }

        @Test
        func `rejects a single byte and restores the cursor`() {
            var input = bytes(0x1F)[...]
            #expect(throws: IETF.RFC.`768`.Port.Error.insufficientBytes) {
                try IETF.RFC.`768`.Port.coder.parse(&input)
            }
            #expect(input.count == 1)
        }

        @Test
        func `writes two network-order bytes`() throws {
            var bytes55: [Byte] = []
            try IETF.RFC.`768`.Port.coder.serialize(IETF.RFC.`768`.Port(8080), into: &bytes55)
            #expect(bytes55 == bytes(0x1F, 0x90))
            var bytes56: [Byte] = []
            try IETF.RFC.`768`.Port.coder.serialize(IETF.RFC.`768`.Port.dns, into: &bytes56)
            #expect(bytes56 == bytes(0x00, 0x35))
        }

        @Test
        func `round-trips`() throws {
            let port = IETF.RFC.`768`.Port(50000)
            var bytes62: [Byte] = []
            try IETF.RFC.`768`.Port.coder.serialize(port, into: &bytes62)
            var input = bytes62[...]
            #expect(try IETF.RFC.`768`.Port.coder.parse(&input) == port)
            #expect(input.isEmpty)
        }
    }

    extension `IETF.RFC.768 Tests`.Coder.`Length Tests` {

        @Test
        func `reads a length that covers the header`() throws {
            var input = bytes(0x00, 0x14)[...]
            let length = try IETF.RFC.`768`.Length.coder.parse(&input)
            #expect(length.rawValue == 20)
            #expect(length.data == 12)
        }

        @Test
        func `rejects a length below the header size and restores the cursor`() {
            var input = bytes(0x00, 0x07)[...]
            #expect(throws: IETF.RFC.`768`.Length.Error.tooShort(7)) {
                try IETF.RFC.`768`.Length.coder.parse(&input)
            }
            #expect(input.count == 2)
        }

        @Test
        func `rejects a single byte and restores the cursor`() {
            var input = bytes(0x00)[...]
            #expect(throws: IETF.RFC.`768`.Length.Error.insufficientBytes) {
                try IETF.RFC.`768`.Length.coder.parse(&input)
            }
            #expect(input.count == 1)
        }

        @Test
        func `rejects empty input`() {
            var input = bytes()[...]
            #expect(throws: IETF.RFC.`768`.Length.Error.empty) {
                try IETF.RFC.`768`.Length.coder.parse(&input)
            }
        }

        @Test
        func `round-trips`() throws {
            let length = try IETF.RFC.`768`.Length(1500)
            var bytes107: [Byte] = []
            try IETF.RFC.`768`.Length.coder.serialize(length, into: &bytes107)
            #expect(bytes107 == bytes(0x05, 0xDC))

            var bytes109: [Byte] = []
            try IETF.RFC.`768`.Length.coder.serialize(length, into: &bytes109)
            var input = bytes109[...]
            #expect(try IETF.RFC.`768`.Length.coder.parse(&input) == length)
        }
    }

    extension `IETF.RFC.768 Tests`.Coder.`Checksum Tests` {

        @Test
        func `reads two network-order bytes`() throws {
            var input = bytes(0xAB, 0xCD)[...]
            let checksum = try IETF.RFC.`768`.Checksum.coder.parse(&input)
            #expect(checksum.rawValue == 0xABCD)
        }

        @Test
        func `rejects a single byte and restores the cursor`() {
            var input = bytes(0xAB)[...]
            #expect(throws: IETF.RFC.`768`.Checksum.Error.insufficientBytes) {
                try IETF.RFC.`768`.Checksum.coder.parse(&input)
            }
            #expect(input.count == 1)
        }

        @Test
        func `rejects empty input`() {
            var input = bytes()[...]
            #expect(throws: IETF.RFC.`768`.Checksum.Error.empty) {
                try IETF.RFC.`768`.Checksum.coder.parse(&input)
            }
        }

        @Test
        func `round-trips`() throws {
            let checksum = IETF.RFC.`768`.Checksum(rawValue: 0xBD52)
            var bytes143: [Byte] = []
            try IETF.RFC.`768`.Checksum.coder.serialize(checksum, into: &bytes143)
            #expect(bytes143 == bytes(0xBD, 0x52))

            var bytes145: [Byte] = []
            try IETF.RFC.`768`.Checksum.coder.serialize(checksum, into: &bytes145)
            var input = bytes145[...]
            #expect(try IETF.RFC.`768`.Checksum.coder.parse(&input) == checksum)
        }

        @Test
        func `computes the checksum a receiver verifies`() throws {
            let datagram = try IETF.RFC.`768`.Datagram(
                source: .init(8080),
                destination: .syslog,
                data: bytes(0xDE, 0xAD, 0xBE, 0xEF)
            )
            let pseudoHeader = IETF.RFC.`768`.PseudoHeader(
                source: try .init("192.168.1.1"),
                destination: try .init("192.168.1.2"),
                length: datagram.header.length.rawValue
            )

            let checksummed = datagram.withChecksum(pseudo: pseudoHeader)

            #expect(checksummed.header.checksum.rawValue == 0xBD52)
            #expect(checksummed.data == datagram.data)

            var pseudoBytes: [Byte] = []
            IETF.RFC.`768`.PseudoHeader.serialize(pseudoHeader, into: &pseudoBytes)

            var headerBytes: [Byte] = []
            IETF.RFC.`768`.Header.serialize(checksummed.header, into: &headerBytes)

            #expect(
                IETF.RFC.`768`.Checksum.verify(
                    pseudo: pseudoBytes,
                    header: headerBytes,
                    data: checksummed.data
                )
            )
        }

        @Test
        func `a corrupted payload no longer verifies`() throws {
            let datagram = try IETF.RFC.`768`.Datagram(
                source: .init(8080),
                destination: .syslog,
                data: bytes(0xDE, 0xAD, 0xBE, 0xEF)
            )
            let pseudoHeader = IETF.RFC.`768`.PseudoHeader(
                source: try .init("192.168.1.1"),
                destination: try .init("192.168.1.2"),
                length: datagram.header.length.rawValue
            )
            let checksummed = datagram.withChecksum(pseudo: pseudoHeader)

            var pseudoBytes: [Byte] = []
            IETF.RFC.`768`.PseudoHeader.serialize(pseudoHeader, into: &pseudoBytes)

            var headerBytes: [Byte] = []
            IETF.RFC.`768`.Header.serialize(checksummed.header, into: &headerBytes)

            #expect(
                !IETF.RFC.`768`.Checksum.verify(
                    pseudo: pseudoBytes,
                    header: headerBytes,
                    data: bytes(0xDE, 0xAD, 0xBE, 0xEE)
                )
            )
        }

        @Test
        func `an odd-length payload is padded with a zero octet`() throws {
            let datagram = try IETF.RFC.`768`.Datagram(
                source: .init(12345),
                destination: .dns,
                data: bytes(0xFF)
            )
            let pseudoHeader = IETF.RFC.`768`.PseudoHeader(
                source: try .init("10.0.0.1"),
                destination: try .init("10.0.0.2"),
                length: datagram.header.length.rawValue
            )

            #expect(datagram.withChecksum(pseudo: pseudoHeader).header.checksum.rawValue == 0xBC6A)
        }

        @Test
        func `a checksum that computes to zero is sent as all ones`() throws {
            let datagram = try IETF.RFC.`768`.Datagram(
                source: .init(12345),
                destination: .dns,
                data: bytes(0xBB, 0x69)
            )
            let pseudoHeader = IETF.RFC.`768`.PseudoHeader(
                source: try .init("10.0.0.1"),
                destination: try .init("10.0.0.2"),
                length: datagram.header.length.rawValue
            )

            let checksummed = datagram.withChecksum(pseudo: pseudoHeader)

            #expect(checksummed.header.checksum.rawValue == 0xFFFF)
            #expect(!checksummed.header.checksum.isAbsent)
        }

        @Test
        func `a sum past thirty-two bits keeps every carry`() {
            let data = [Byte](repeating: Byte(bitPattern: 0xFF), count: 131_076) + bytes(0x12, 0x34)

            #expect(IETF.RFC.`768`.Checksum.compute(pseudo: [], header: [], data: data).rawValue == 0xEDCB)
            #expect(IETF.RFC.`768`.Checksum.verify(pseudo: [], header: bytes(0xED, 0xCB), data: data))
            #expect(!IETF.RFC.`768`.Checksum.verify(pseudo: [], header: bytes(0xED, 0xCA), data: data))
        }

        @Test(
            arguments: [
                [0x0000], [0x0001], [0xFFFE], [0xFFFF], [0xFFFF, 0x0001], [0xFFFF, 0xFFFF], [0xFFFE, 0x0001],
                [0x9E37, 0x79B9, 0x7F4A, 0x7C15, 0xF39C, 0xC060, 0x5CED, 0xC834],
            ] as [[UInt16]]
        )
        func `the checksum is the complement of the sum modulo 65535`(words: [UInt16]) {
            let data = words.flatMap { bytes(UInt8($0 >> 8), UInt8($0 & 0xFF)) }
            let remainder = words.reduce(0) { $0 + Int($1) } % 0xFFFF

            let checksum = IETF.RFC.`768`.Checksum.compute(pseudo: [], header: [], data: data)

            #expect(Int(checksum.rawValue) == 0xFFFF - remainder)
        }
    }

    extension `IETF.RFC.768 Tests`.Coder.`Header Tests` {

        @Test
        func `reads the eight header bytes`() throws {
            var input = bytes(
                0x30,
                0x39,
                0x00,
                0x35,
                0x00,
                0x14,
                0x00,
                0x00
            )[...]
            let header = try IETF.RFC.`768`.Header.coder.parse(&input)
            #expect(header.source.rawValue == 12345)
            #expect(header.destination == .dns)
            #expect(header.length.rawValue == 20)
            #expect(header.checksum.isAbsent)
            #expect(input.isEmpty)
        }

        @Test
        func `writes the eight header bytes`() throws {
            let header = IETF.RFC.`768`.Header(
                source: .init(12345),
                destination: .dns,
                length: try .init(20),
                checksum: IETF.RFC.`768`.Checksum(rawValue: 0xABCD)
            )
            var bytes273: [Byte] = []
            try IETF.RFC.`768`.Header.coder.serialize(header, into: &bytes273)
            #expect(bytes273 == bytes(0x30, 0x39, 0x00, 0x35, 0x00, 0x14, 0xAB, 0xCD))
        }

        @Test
        func `round-trips a header through bytes`() throws {
            let original = IETF.RFC.`768`.Header(
                source: .init(8080),
                destination: .ntp,
                length: try .init(16),
                checksum: IETF.RFC.`768`.Checksum(rawValue: 0xABCD)
            )

            var bytes285: [Byte] = []
            try IETF.RFC.`768`.Header.coder.serialize(original, into: &bytes285)
            var input = bytes285[...]
            #expect(try IETF.RFC.`768`.Header.coder.parse(&input) == original)
        }

        @Test
        func `reports which field rejected the bytes`() {
            var input = bytes(0x30, 0x39, 0x00, 0x35, 0x00, 0x07, 0x00, 0x00)[...]
            #expect(throws: IETF.RFC.`768`.Header.Error.length(.tooShort(7))) {
                try IETF.RFC.`768`.Header.coder.parse(&input)
            }
            #expect(input.count == 8)
        }

        @Test
        func `rejects empty input as a missing source port`() {
            var input = bytes()[...]
            #expect(throws: IETF.RFC.`768`.Header.Error.source(.empty)) {
                try IETF.RFC.`768`.Header.coder.parse(&input)
            }
        }

        @Test(
            arguments: [
                (1, .source(.insufficientBytes)),
                (2, .destination(.empty)),
                (3, .destination(.insufficientBytes)),
                (4, .length(.empty)),
                (6, .checksum(.empty)),
                (7, .checksum(.insufficientBytes)),
            ] as [(Int, IETF.RFC.`768`.Header.Error)]
        )
        func `names the field where the bytes end and restores the cursor`(
            count: Int,
            error: IETF.RFC.`768`.Header.Error
        ) {
            let wire = bytes(0x30, 0x39, 0x00, 0x35, 0x00, 0x14, 0x00, 0x00).prefix(count)
            var input = wire
            #expect(throws: error) {
                try IETF.RFC.`768`.Header.coder.parse(&input)
            }
            #expect(input == wire)
        }

        @Test
        func `rejects a truncated header and restores the cursor`() {
            var input = bytes(0x30, 0x39, 0x00, 0x35, 0x00)[...]
            #expect(throws: IETF.RFC.`768`.Header.Error.length(.insufficientBytes)) {
                try IETF.RFC.`768`.Header.coder.parse(&input)
            }
            #expect(input.count == 5)
        }
    }

    extension `IETF.RFC.768 Tests`.Coder.`Pseudo Header Tests` {

        @Test
        func `writes the addresses, a zero octet, the protocol number and the length`() throws {
            let pseudoHeader = IETF.RFC.`768`.PseudoHeader(
                source: try .init("192.168.1.1"),
                destination: try .init("192.168.1.2"),
                length: 12
            )

            var buffer: [Byte] = []
            IETF.RFC.`768`.PseudoHeader.serialize(pseudoHeader, into: &buffer)

            #expect(
                buffer
                    == bytes(
                        0xC0,
                        0xA8,
                        0x01,
                        0x01,
                        0xC0,
                        0xA8,
                        0x01,
                        0x02,
                        0x00,
                        0x11,
                        0x00,
                        0x0C
                    )
            )
        }
    }

    extension `IETF.RFC.768 Tests`.Coder.`Datagram Tests` {

        @Test
        func `writes the header then the payload`() throws {
            let datagram = try IETF.RFC.`768`.Datagram(
                source: .init(8080),
                destination: .syslog,
                data: bytes(0xDE, 0xAD, 0xBE, 0xEF)
            )
            var bytes350: [Byte] = []
            try IETF.RFC.`768`.Datagram.coder.serialize(datagram, into: &bytes350)
            #expect(
                bytes350
                    == bytes(
                        0x1F,
                        0x90,
                        0x02,
                        0x02,
                        0x00,
                        0x0C,
                        0x00,
                        0x00,
                        0xDE,
                        0xAD,
                        0xBE,
                        0xEF
                    )
            )
        }

        @Test
        func `round-trips a datagram through bytes`() throws {
            let original = try IETF.RFC.`768`.Datagram(
                source: .init(8080),
                destination: .syslog,
                data: bytes(0xDE, 0xAD, 0xBE, 0xEF)
            )

            var bytes368: [Byte] = []
            try IETF.RFC.`768`.Datagram.coder.serialize(original, into: &bytes368)
            var input = bytes368[...]
            #expect(try IETF.RFC.`768`.Datagram.coder.parse(&input) == original)
            #expect(input.isEmpty)
        }

        @Test
        func `stops after the length the header declares`() throws {
            var input = bytes(
                0x1F,
                0x90,
                0x02,
                0x02,
                0x00,
                0x0A,
                0x00,
                0x00,
                0xDE,
                0xAD,
                0xBE,
                0xEF
            )[...]
            let datagram = try IETF.RFC.`768`.Datagram.coder.parse(&input)
            #expect(datagram.data == bytes(0xDE, 0xAD))
            #expect(input == bytes(0xBE, 0xEF)[...])
        }

        @Test
        func `reads a datagram without a payload`() throws {
            var input = bytes(0x00, 0x35, 0x30, 0x39, 0x00, 0x08, 0x00, 0x00)[...]
            let datagram = try IETF.RFC.`768`.Datagram.coder.parse(&input)
            #expect(datagram.header.source == .dns)
            #expect(datagram.data.isEmpty)
        }

        @Test
        func `rejects a datagram whose payload is short and restores the cursor`() throws {
            let original = try IETF.RFC.`768`.Datagram(
                source: .init(8080),
                destination: .syslog,
                data: bytes(0xDE, 0xAD, 0xBE, 0xEF)
            )

            var bytes401: [Byte] = []
            try IETF.RFC.`768`.Datagram.coder.serialize(original, into: &bytes401)
            var buffer = bytes401
            buffer.removeLast(2)

            var input = buffer[...]
            #expect(throws: IETF.RFC.`768`.Datagram.Error.insufficientData(expected: 4, got: 2)) {
                try IETF.RFC.`768`.Datagram.coder.parse(&input)
            }
            #expect(input.count == buffer.count)
        }

        @Test
        func `rejects a bad header and restores the cursor`() {
            var input = bytes(0x1F, 0x90, 0x02, 0x02, 0x00, 0x07, 0x00, 0x00, 0xFF)[...]
            #expect(throws: IETF.RFC.`768`.Datagram.Error.header(.length(.tooShort(7)))) {
                try IETF.RFC.`768`.Datagram.coder.parse(&input)
            }
            #expect(input.count == 9)
        }

        @Test
        func `rejects empty input`() {
            var input = bytes()[...]
            #expect(throws: IETF.RFC.`768`.Datagram.Error.header(.source(.empty))) {
                try IETF.RFC.`768`.Datagram.coder.parse(&input)
            }
        }
    }

    extension `IETF.RFC.768 Tests`.Coder.`Wire Vector Tests` {

        @Test
        func `a name-service query from 10.0.0.1 to 10.0.0.2`() throws {
            let wire = bytes(
                0x30,
                0x39,
                0x00,
                0x35,
                0x00,
                0x0C,
                0xBB,
                0x64,
                0x00,
                0x01,
                0x00,
                0x00
            )

            var input = wire[...]
            let datagram = try IETF.RFC.`768`.Datagram.coder.parse(&input)
            #expect(datagram.header.source.rawValue == 12345)
            #expect(datagram.header.destination == .dns)
            #expect(datagram.header.length.rawValue == 12)
            #expect(datagram.header.checksum.rawValue == 0xBB64)
            #expect(datagram.data == bytes(0x00, 0x01, 0x00, 0x00))
            #expect(input.isEmpty)

            let pseudoHeader = IETF.RFC.`768`.PseudoHeader(
                source: try .init("10.0.0.1"),
                destination: try .init("10.0.0.2"),
                length: datagram.header.length.rawValue
            )
            #expect(datagram.withChecksum(pseudo: pseudoHeader) == datagram)
            var bytes456: [Byte] = []
            try IETF.RFC.`768`.Datagram.coder.serialize(datagram, into: &bytes456)
            #expect(bytes456 == wire)
        }

        @Test
        func `a syslog datagram from 192.168.1.1 to 192.168.1.2`() throws {
            let wire = bytes(
                0x1F,
                0x90,
                0x02,
                0x02,
                0x00,
                0x0C,
                0xBD,
                0x52,
                0xDE,
                0xAD,
                0xBE,
                0xEF
            )

            var input = wire[...]
            let datagram = try IETF.RFC.`768`.Datagram.coder.parse(&input)

            let pseudoHeader = IETF.RFC.`768`.PseudoHeader(
                source: try .init("192.168.1.1"),
                destination: try .init("192.168.1.2"),
                length: datagram.header.length.rawValue
            )

            var pseudoBytes: [Byte] = []
            IETF.RFC.`768`.PseudoHeader.serialize(pseudoHeader, into: &pseudoBytes)

            var headerBytes: [Byte] = []
            IETF.RFC.`768`.Header.serialize(datagram.header, into: &headerBytes)

            #expect(IETF.RFC.`768`.Checksum.verify(pseudo: pseudoBytes, header: headerBytes, data: datagram.data))
            var bytes485: [Byte] = []
            try IETF.RFC.`768`.Datagram.coder.serialize(datagram, into: &bytes485)
            #expect(bytes485 == wire)
        }
    }
#endif
