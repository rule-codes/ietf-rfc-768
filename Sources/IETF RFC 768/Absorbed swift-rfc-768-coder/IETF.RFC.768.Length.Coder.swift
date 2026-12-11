#if Coder
    import Binary
    public import Byte
    public import Coder
    public import Cursor
    import Parser
    import Serializer

    extension IETF.RFC.`768`.Length {
        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
            public init() {}
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`768`.Length.Coder {
        public typealias Output = IETF.RFC.`768`.Length

        public typealias Failure = IETF.RFC.`768`.Length.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let start = input.checkpoint
            guard let high = input.next() else {
                throw .empty
            }
            guard let low = input.next() else {
                input.seek(to: start)
                throw .insufficientBytes
            }
            let value = UInt16(high.bitPattern) << 8 | UInt16(low.bitPattern)
            do throws(IETF.RFC.`768`.Length.Error) {
                return try IETF.RFC.`768`.Length(rawValue: value)
            } catch {
                input.seek(to: start)
                throw error
            }
        }

        public borrowing func serialize(_ output: Output, into buffer: inout Buffer) throws(Failure) {
            IETF.RFC.`768`.Length.serialize(output, into: &buffer)
        }
    }
#endif
