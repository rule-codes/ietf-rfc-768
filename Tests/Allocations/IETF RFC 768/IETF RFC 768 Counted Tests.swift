#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import IETF_RFC_791
    import IETF_RFC_768
    import Testing

    extension Allocations {
        @Test
        func `Datagram.Error.description builds its message`() {
            Self.record("IETF.RFC.`768`.Datagram.Error.description", expected: 3) {
                Benchmark.consume(IETF.RFC.`768`.Datagram.Error.dataTooLarge(1).description)
            }
        }

        @Test
        func `PseudoHeader.serialize fills a new buffer`() {
            let header = IETF.RFC.`768`.PseudoHeader(source: .any, destination: .any, length: 8)
            // CEILING: the twelve bytes go into an empty buffer, whose storage the result holds.
            Self.record("IETF.RFC.`768`.PseudoHeader.serialize(_:into:)", expected: 1) {
                var buffer: [Byte] = []
                IETF.RFC.`768`.PseudoHeader.serialize(header, into: &buffer)
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `Header.Error.description builds its message`() {
            Self.record("IETF.RFC.`768`.Header.Error.description", expected: 2) {
                Benchmark.consume(IETF.RFC.`768`.Header.Error.source(.empty).description)
            }
        }

        @Test
        func `Length.data reads the payload size`() throws {
            let length = try IETF.RFC.`768`.Length(20)
            Self.record("IETF.RFC.`768`.Length.data", expected: 0) {
                Benchmark.consume(length.data)
            }
        }

        @Test
        func `Header.Coder.parse reads the fields in place`() {
            let wire = ([0x30, 0x39, 0x00, 0x35, 0x00, 0x0A, 0x00, 0x00] as [UInt8]).map(Byte.init(bitPattern:))
            Self.record("IETF.RFC.`768`.Header.Coder.parse(_:)", expected: 0) {
                var input = wire[...]
                do throws(IETF.RFC.`768`.Header.Error) {
                    Benchmark.consume(try IETF.RFC.`768`.Header.coder.parse(&input))
                } catch {
                    Issue.record(error)
                }
            }
        }

        @Test
        func `Datagram.Coder.parse holds the payload`() {
            let wire = ([0x30, 0x39, 0x00, 0x35, 0x00, 0x0A, 0x00, 0x00, 0xDE, 0xAD] as [UInt8]).map(Byte.init(bitPattern:))
            // CEILING: the payload is copied into the array the datagram holds.
            Self.record("IETF.RFC.`768`.Datagram.Coder.parse(_:)", expected: 1) {
                var input = wire[...]
                do throws(IETF.RFC.`768`.Datagram.Error) {
                    Benchmark.consume(try IETF.RFC.`768`.Datagram.coder.parse(&input))
                } catch {
                    Issue.record(error)
                }
            }
        }
    }
#endif
