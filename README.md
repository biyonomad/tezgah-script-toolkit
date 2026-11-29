# Tezgah Script Toolkit

A Swift command-line tool that previews script cues and preserves spoken text.

## Problem

Production cues embedded in a script can obscure the spoken copy during rehearsal.

## Features

Known delivery markers and B-roll cues, emphasis spans, Unicode-safe ranges, and an optional cue display. Unknown bracketed text stays in the script.

## Technology

Swift 6, Foundation and Swift Package Manager.

## Architecture

`PrompterText.swift` splits text using the delivery cue grammar. The command reads a synthetic example or standard input and renders plain text.

## Installation

Use Swift 6 with Swift Testing support. Run `swift build` in this directory.

## Demo

Run `swift run tezgah-script` or `swift run tezgah-script --show-markers`.

## Integrations and privacy

Input is processed in memory and written to standard output. There are zero external package dependencies. This edition requires no account or service configuration.

## Status and scope

Demo edition. This is the native app’s script cue parser with a new command-line entry point. The larger studio app covers channel analytics, account connections, AI providers, publishing and a native UI. Those workflows are outside this edition. Cue labels follow the original Turkish and symbolic grammar.

## Tests

Run `swift test`. The regression covers cue visibility, Unicode and unknown brackets.

## License

The owner’s licensing decision is pending.
