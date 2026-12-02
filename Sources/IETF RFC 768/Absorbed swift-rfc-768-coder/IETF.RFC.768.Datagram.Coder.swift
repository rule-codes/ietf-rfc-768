#if Coder
    import Binary
    public import Byte
    public import Coder
    public import Cursor
    import Parser
    import Serializer

    extension IETF.RFC.`768`.Datagram {
        public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
            public init() {}
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`768`.Datagram.Coder {
        public typealias Output = IETF.RFC.`768`.Datagram

        public typealias Failure = IETF.RFC.`768`.Datagram.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let start = input.checkpoint

            let header: IETF.RFC.`768`.Header
            do throws(IETF.RFC.`768`.Header.Error) {
                header = try IETF.RFC.`768`.Header.Coder<Input, Buffer>().parse(&input)
            } catch {
                input.seek(to: start)
                throw .header(error)
            }

            let expected = Int(header.length.data)
            var data: [Byte] = []
            data.reserveCapacity(expected)

            while data.count < expected {
                guard let byte = input.next() else {
                    input.seek(to: start)
                    throw .insufficientData(expected: expected, got: data.count)
                }
                data.append(byte)
            }

            return IETF.RFC.`768`.Datagram(__unchecked: (), header: header, data: data)
        }

        public borrowing func serialize(_ output: Output, into buffer: inout Buffer) throws(Failure) {
            IETF.RFC.`768`.Datagram.serialize(output, into: &buffer)
        }
    }
#endif
