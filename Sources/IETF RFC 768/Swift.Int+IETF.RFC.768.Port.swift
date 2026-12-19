extension Swift.Int {

    public init(_ port: IETF.RFC.`768`.Port) {
        self.init(port.rawValue)
    }
}
