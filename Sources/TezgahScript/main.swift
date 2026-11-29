import Foundation

let arguments = Array(CommandLine.arguments.dropFirst())
let sample = "Welcome. [//] Show *one detail*. [B:sample illustration]"
if !arguments.allSatisfy({ $0 == "--show-markers" || $0 == "--stdin" }) {
    FileHandle.standardError.write(Data("Usage: tezgah-script [--stdin] [--show-markers]\n".utf8))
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
