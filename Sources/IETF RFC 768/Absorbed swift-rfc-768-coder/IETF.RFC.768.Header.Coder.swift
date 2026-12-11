#if Coder
    import Binary
    public import Byte
    public import Coder
    public import Cursor
    import Parser
    import Serializer

    extension IETF.RFC.`768`.Header {
        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {
            public init() {}
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`768`.Header.Coder {
        public typealias Output = IETF.RFC.`768`.Header

        public typealias Failure = IETF.RFC.`768`.Header.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> Output {
            let start = input.checkpoint

            let source: IETF.RFC.`768`.Port
            do throws(IETF.RFC.`768`.Port.Error) {
                source = try IETF.RFC.`768`.Port.Coder<Input, Buffer>().parse(&input)
            } catch {
                input.seek(to: start)
                throw .source(error)
            }

            let destination: IETF.RFC.`768`.Port
            do throws(IETF.RFC.`768`.Port.Error) {
                destination = try IETF.RFC.`768`.Port.Coder<Input, Buffer>().parse(&input)
            } catch {
                input.seek(to: start)
                throw .destination(error)
            }

            let length: IETF.RFC.`768`.Length
            do throws(IETF.RFC.`768`.Length.Error) {
                length = try IETF.RFC.`768`.Length.Coder<Input, Buffer>().parse(&input)
            } catch {
                input.seek(to: start)
                throw .length(error)
            }

            let checksum: IETF.RFC.`768`.Checksum
            do throws(IETF.RFC.`768`.Checksum.Error) {
                checksum = try IETF.RFC.`768`.Checksum.Coder<Input, Buffer>().parse(&input)
            } catch {
                input.seek(to: start)
                throw .checksum(error)
            }

            return IETF.RFC.`768`.Header(
                source: source,
                destination: destination,
                length: length,
                checksum: checksum
            )
        }

        public borrowing func serialize(_ output: Output, into buffer: inout Buffer) throws(Failure) {
            IETF.RFC.`768`.Header.serialize(output, into: &buffer)
        }
    }
#endif
