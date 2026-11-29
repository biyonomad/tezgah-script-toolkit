# Tezgah Script and Caption Toolkit

This Swift package recovers the Tezgah teleprompter cue engine and original VTT/SRT caption parser and track-selection logic. It also retains the authorized YouTube caption request behind credential and transport protocols.

## Use

Build with Swift 6. Run `swift run tezgah-script` for the cue preview or `swift run tezgah-script --captions < examples/demo.vtt` for timed caption JSON. Run `swift test` for Unicode, cue validation and the synthetic API retry.

## Integration boundary

The CLI works offline. Caption downloads require an application to supply its own appropriately scoped OAuth session and transport. The repository includes no sign-in flow or channel configuration. The wider studio’s UI, database, cover generation, publishing and channel analytics are outside this toolkit.

## License

The owner’s licensing decision is pending.
