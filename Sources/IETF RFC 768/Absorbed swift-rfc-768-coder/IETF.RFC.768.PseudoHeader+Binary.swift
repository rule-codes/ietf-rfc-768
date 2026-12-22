#if Coder
    public import Binary
    public import Byte
    import IETF_RFC_791
    private typealias IPProtocol = IETF.RFC.`791`.`Protocol`

    extension IETF.RFC.`768`.PseudoHeader: Binary.Serializable {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ pseudoHeader: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            if buffer.isEmpty { buffer.reserveCapacity(12) }
            IETF.RFC.`791`.IPv4.Address.serialize(pseudoHeader.source, into: &buffer)
            IETF.RFC.`791`.IPv4.Address.serialize(pseudoHeader.destination, into: &buffer)

            buffer.append(Byte(bitPattern: 0))
            IPProtocol.serialize(IETF.RFC.`768`.protocolNumber, into: &buffer)

            buffer.append(Byte(bitPattern: UInt8(pseudoHeader.length >> 8)))
            buffer.append(Byte(bitPattern: UInt8(pseudoHeader.length & 0xFF)))
        }
    }
#endif
