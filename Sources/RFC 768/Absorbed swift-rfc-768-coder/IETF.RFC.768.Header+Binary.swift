#if Coder
    public import Binary
    public import Byte

    extension IETF.RFC.`768`.Header: Binary.Serializable {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ header: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            IETF.RFC.`768`.Port.serialize(header.source, into: &buffer)
            IETF.RFC.`768`.Port.serialize(header.destination, into: &buffer)
            IETF.RFC.`768`.Length.serialize(header.length, into: &buffer)
            IETF.RFC.`768`.Checksum.serialize(header.checksum, into: &buffer)
        }
    }
#endif
