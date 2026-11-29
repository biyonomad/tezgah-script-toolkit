import Foundation

struct PrompterSpan: Equatable {
    let text: String
    let marker: Bool
    let emphasis: Bool
}

enum Prompter {
    static let deliveryMarkerPattern = #"\[(?:↑|↓|/|//|hız\+|hız-|gülümse|kameraya bak|el hareketi|KESME)\]|\[B:[^]\n]*\]|\*([^*\n]+)\*"#
    static func prompterSpans(_ text: String,shown: Set<String>) -> [PrompterSpan] {
        let source = text as NSString
        var spans: [PrompterSpan] = [],offset = 0
        let regex = try! NSRegularExpression(pattern: deliveryMarkerPattern)
        for match in regex.matches(in: text, range: NSRange(text.startIndex..., in: text)) {
            if match.range.location>offset { spans.append(PrompterSpan(text:source.substring(with:NSRange(location:offset,length:match.range.location-offset)),marker:false,emphasis:false)) }
            let raw = source.substring(with:match.range)
            if raw.hasPrefix("*") {
                spans.append(PrompterSpan(text:String(raw.dropFirst().dropLast()),marker:false,emphasis:shown.contains("emphasis")))
            } else if shown.contains(raw.hasPrefix("[B:") ? "broll":raw) {
                spans.append(PrompterSpan(text:raw,marker:true,emphasis:false))
            }
            offset = match.range.location+match.range.length
        }
        if offset<source.length { spans.append(PrompterSpan(text:source.substring(from:offset),marker:false,emphasis:false)) }
        return spans
    }
}
