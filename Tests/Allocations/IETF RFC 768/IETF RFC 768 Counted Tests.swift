#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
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
        func `Header.Error.description builds its message`() {
            Self.record("IETF.RFC.`768`.Header.Error.description", expected: 2) {
                Benchmark.consume(IETF.RFC.`768`.Header.Error.source(.empty).description)
            }
        }
    }
#endif
