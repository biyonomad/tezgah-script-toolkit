import Foundation

struct CaptionCue: Equatable, Codable {
    let start: Double
    let end: Double
    let text: String
}

enum CaptionParser {
    static func parse(_ value: String) throws -> [CaptionCue] {
        guard value.utf8.count<=10_000_000 else { throw NativeError.message("Altyazı dosyası çok büyük.") }
        let normalized = value.replacingOccurrences(of:"\r\n",with:"\n").trimmingCharacters(in:CharacterSet(charactersIn:"\u{feff}"))
        let regex = try NSRegularExpression(pattern:#"\n\s*\n"#)
        let range = NSRange(normalized.startIndex...,in:normalized)
        var blocks: [String] = [],last = normalized.startIndex
        for match in regex.matches(in:normalized,range:range) {
            if let r = Range(match.range,in:normalized) { blocks.append(String(normalized[last..<r.lowerBound]));last = r.upperBound }
        }
        blocks.append(String(normalized[last...]))
        var cues: [CaptionCue] = []
        for block in blocks {
            let lines = block.components(separatedBy:"\n")
            guard let first = lines.first,!["NOTE","STYLE","REGION","WEBVTT"].contains(where:first.hasPrefix),
                  let timing = lines.firstIndex(where:{$0.contains("-->")}) else { continue }
            let parts = lines[timing].components(separatedBy:"-->")
            guard parts.count == 2,let ending = parts[1].split(whereSeparator:\.isWhitespace).first else { throw NativeError.message("Altyazı zaman damgası geçersiz.") }
            let start = try seconds(parts[0].trimmingCharacters(in:.whitespaces)),end = try seconds(String(ending))
            guard end>start else { throw NativeError.message("Altyazı bitişi başlangıçtan sonra olmalı.") }
            let raw = lines.dropFirst(timing+1).joined(separator:" ").replacingOccurrences(of:"<[^>]*>",with:"",options:.regularExpression)
            let text = decodeEntities(raw).trimmingCharacters(in:.whitespacesAndNewlines)
            if !text.isEmpty { cues.append(CaptionCue(start:start,end:end,text:text)) }
        }
        return cues.sorted{$0.start<$1.start}
    }
    static func seconds(_ value: String) throws -> Double {
        let parts = value.replacingOccurrences(of:",",with:".").split(separator:":").map{Double($0)}
        guard (2...3).contains(parts.count),parts.allSatisfy({$0.map{$0.isFinite && $0>=0} == true}),
              (parts.last ?? nil).map({$0<60}) == true,parts[parts.count-2].map({$0<60}) == true else { throw NativeError.message("Altyazı zaman damgası geçersiz.") }
        return parts.reversed().enumerated().reduce(0){$0+($1.element ?? 0)*pow(60,Double($1.offset))}
    }
    static func decodeEntities(_ value: String) -> String {
        var value = value
        for (entity,text) in ["&lt;":"<","&gt;":">","&quot;":"\"","&#39;":"'","&apos;":"'","&nbsp;":" "] { value = value.replacingOccurrences(of:entity,with:text) }
        if let regex = try? NSRegularExpression(pattern:"&#(x[0-9a-fA-F]+|[0-9]+);") {
            for match in regex.matches(in:value,range:NSRange(value.startIndex...,in:value)).reversed() {
                guard let whole = Range(match.range,in:value),let number = Range(match.range(at:1),in:value) else { continue }
                let token = String(value[number]),raw = token.hasPrefix("x") ? UInt32(token.dropFirst(),radix:16):UInt32(token)
                if let raw,let scalar = UnicodeScalar(raw) { value.replaceSubrange(whole,with:String(scalar)) }
            }
        }
        return value.replacingOccurrences(of:"&amp;",with:"&")
    }
    static func chooseTrack(_ items: [Row]) -> Row? {
        let manual = items.filter { row in
            let snippet = row["snippet"] as? Row ?? [:]
            return (snippet["language"] as? String ?? "").split(separator:"-").first == "tr" && snippet["trackKind"] as? String != "ASR"
        }
        let automatic = items.filter{($0["snippet"] as? Row)?["trackKind"] as? String == "ASR"}.sorted{
            let a = (($0["snippet"] as? Row)?["language"] as? String ?? "").hasPrefix("tr")
            let b = (($1["snippet"] as? Row)?["language"] as? String ?? "").hasPrefix("tr")
            return a && !b
        }
        return (manual+automatic).first
    }
}


typealias Row = [String: Any]

enum NativeError: LocalizedError {
    case message(String)
    var errorDescription: String? {
        switch self { case .message(let message): return message }
    }
}
