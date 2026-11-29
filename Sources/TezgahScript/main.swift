import Foundation

let arguments = Array(CommandLine.arguments.dropFirst())
if arguments == ["--captions"] {
    let input = FileHandle.standardInput.readData(ofLength: 10_000_001)
    do {
        guard input.count <= 10_000_000, let text = String(data: input, encoding: .utf8) else {
            throw NativeError.message("Input must be UTF-8 and no larger than 10 MB.")
        }
        let cues = try CaptionParser.parse(text)
        let output = JSONEncoder()
        output.outputFormatting = [.prettyPrinted, .sortedKeys]
        print(String(decoding: try output.encode(cues), as: UTF8.self))
        exit(0)
    } catch {
        FileHandle.standardError.write(Data((error.localizedDescription + "\n").utf8))
        exit(2)
    }
}
let sample = "Welcome. [//] Show *one detail*. [B:sample illustration]"
if !arguments.allSatisfy({ $0 == "--show-markers" || $0 == "--stdin" }) {
    FileHandle.standardError.write(Data("Usage: tezgah-script [--stdin] [--show-markers] or --captions\n".utf8))
    exit(64)
}
let text = arguments.contains("--stdin")
    ? String(decoding: FileHandle.standardInput.readDataToEndOfFile(), as: UTF8.self)
    : sample
let visible: Set<String> = arguments.contains("--show-markers")
    ? ["[↑]", "[↓]", "[/]", "[//]", "[hız+]", "[hız-]", "[gülümse]", "[kameraya bak]", "[el hareketi]", "[KESME]", "broll", "emphasis"]
    : []
for span in Prompter.prompterSpans(text, shown: visible) {
    print(span.emphasis ? "*\(span.text)*" : span.text, terminator: "")
}
print()
