import Testing
@testable import TezgahScript

@MainActor
struct PrompterTextTests {
    @Test func markerVisibilityKeepsSpokenWordsAndUnicodeWhileStylingOnlyAllowedMarkers() {
        let text = "😀 [TEST] [↑] Merhaba *önemli söz* [B:evrak] [//] [gülümse] dünya."
        let hidden = Prompter.prompterSpans(text,shown:[])
        #expect(hidden.map(\.text).joined() == "😀 [TEST]  Merhaba önemli söz    dünya.")
        #expect(hidden.allSatisfy{!$0.marker && !$0.emphasis})
        let shown = Prompter.prompterSpans(text,shown:["[↑]","emphasis","broll"])
        #expect(shown.filter(\.marker).map(\.text) == ["[↑]","[B:evrak]"])
        #expect(shown.filter(\.emphasis).map(\.text) == ["önemli söz"])
        #expect(shown.map(\.text).joined().contains("[TEST]"))
        #expect(Prompter.prompterSpans("",shown:[]).isEmpty)
    }
}
