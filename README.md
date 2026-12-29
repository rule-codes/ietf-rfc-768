# ietf-rfc-768

An independent implementation of IETF RFC 768. Not affiliated with, endorsed by or certified by the IETF.

Use this package when you build, read or checksum UDP datagrams as defined by RFC 768.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-768", branch: "main")`
- `.product(name: "IETF RFC 768", package: "ietf-rfc-768")`
- `.product(name: "IETF RFC 768 Standard Library Integration", package: "ietf-rfc-768")`
- `.product(name: "IETF RFC 768 Foundation Integration", package: "ietf-rfc-768")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 768` (library)
- `IETF RFC 768 Standard Library Integration` (library)
- `IETF RFC 768 Foundation Integration` (library)

## Traits

- `Coder`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_768

- `IETF.RFC.768` (enum)
- `IETF.RFC.768.Checksum` (struct)
- `IETF.RFC.768.Checksum.Coder` (struct)
- `IETF.RFC.768.Checksum.Coder.Failure` (typealias)
- `IETF.RFC.768.Checksum.Coder.Output` (typealias)
- `IETF.RFC.768.Checksum.Error` (enum)
- `IETF.RFC.768.Datagram` (struct)
- `IETF.RFC.768.Datagram.Coder` (struct)
- `IETF.RFC.768.Datagram.Coder.Failure` (typealias)
- `IETF.RFC.768.Datagram.Coder.Output` (typealias)
- `IETF.RFC.768.Datagram.Error` (enum)
- `IETF.RFC.768.Header` (struct)
- `IETF.RFC.768.Header.Coder` (struct)
- `IETF.RFC.768.Header.Coder.Failure` (typealias)
- `IETF.RFC.768.Header.Coder.Output` (typealias)
- `IETF.RFC.768.Header.Error` (enum)
- `IETF.RFC.768.Length` (struct)
- `IETF.RFC.768.Length.Coder` (struct)
- `IETF.RFC.768.Length.Coder.Failure` (typealias)
- `IETF.RFC.768.Length.Coder.Output` (typealias)
- `IETF.RFC.768.Length.Error` (enum)
- `IETF.RFC.768.Port` (struct)
- `IETF.RFC.768.Port.Coder` (struct)
- `IETF.RFC.768.Port.Coder.Failure` (typealias)
- `IETF.RFC.768.Port.Coder.Output` (typealias)
- `IETF.RFC.768.Port.Error` (enum)
- `IETF.RFC.768.PseudoHeader` (struct)
