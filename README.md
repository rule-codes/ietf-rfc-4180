# ietf-rfc-4180

An independent implementation of IETF RFC 4180. Not affiliated with, endorsed by or certified by the IETF.

RFC 4180: comma-separated values.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-4180", branch: "main")`
- `.product(name: "IETF RFC 4180", package: "ietf-rfc-4180")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Lazy` here has the same name as the one of guillermomuntaner/Burritos; to use both, write:

`.product(name: "Burritos", package: "Burritos", moduleAliases: ["Lazy": "BurritosLazy"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 4180` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_4180

- `IETF.RFC.4180` (enum)
- `IETF.RFC.4180.Document` (struct)
- `IETF.RFC.4180.Document.Coder` (struct)
- `IETF.RFC.4180.Document.Coder.Failure` (typealias)
- `IETF.RFC.4180.Document.Coder.Output` (typealias)
- `IETF.RFC.4180.Error` (struct)
- `IETF.RFC.4180.Error.Reason` (enum)
- `IETF.RFC.4180.Format` (struct)
- `IETF.RFC.4180.Header` (enum)
- `IETF.RFC.4180.Quoting` (enum)
- `IETF.RFC.4180.Reader` (struct)
- `IETF.RFC.4180.Record` (struct)
- `IETF.RFC.4180.Separator` (struct)
- `IETF.RFC.4180.Strictness` (enum)
- `IETF.RFC.4180.Termination` (enum)

## Left out

- Section 1: advice that code cannot carry out. It says why the format is written down and asks nothing of a program.
- Sections 3 and 4: in another package: rule-codes/iana-media-types has text/csv; the values of its parameter header are IETF.RFC.4180.Header here
- Section 5: advice that code cannot carry out. It points to section 3, which warns of hostile and private data in general and names no check.
