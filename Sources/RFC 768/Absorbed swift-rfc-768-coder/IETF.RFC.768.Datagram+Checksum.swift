#if Coder
    import Binary
    import Byte

    extension IETF.RFC.`768`.Datagram {

        public func withChecksum(
            pseudo pseudoHeader: IETF.RFC.`768`.PseudoHeader
        ) -> IETF.RFC.`768`.Datagram {

            var headerBytes: [Byte] = []
            let unchecksummedHeader = IETF.RFC.`768`.Header(
                source: header.source,
                destination: header.destination,
                length: header.length,
                checksum: .zero
            )
            IETF.RFC.`768`.Header.serialize(unchecksummedHeader, into: &headerBytes)

            var pseudoBytes: [Byte] = []
            IETF.RFC.`768`.PseudoHeader.serialize(pseudoHeader, into: &pseudoBytes)

            let checksum = IETF.RFC.`768`.Checksum.compute(
                pseudo: pseudoBytes,
                header: headerBytes,
                data: data
            )

            return IETF.RFC.`768`.Datagram(
                __unchecked: (),
                header: IETF.RFC.`768`.Header(
                    source: header.source,
                    destination: header.destination,
                    length: header.length,
                    checksum: checksum
                ),
                data: data
            )
        }
    }
#endif
