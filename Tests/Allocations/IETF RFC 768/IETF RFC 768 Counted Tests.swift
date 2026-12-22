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
    }
#endif
