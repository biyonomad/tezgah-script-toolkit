import Foundation
import Testing
@testable import TezgahScript

struct CaptionTests {
    @Test func decodesOriginalCaptionGrammar() throws {
        let input = "WEBVTT\n\n00:01.000 --> 00:02.500\n<i>Demo</i> &amp; &#x2605;"
        let cues = try CaptionParser.parse(input)
        #expect(cues == [.init(start: 1, end: 2.5, text: "Demo & ★")])
    }

    @Test func rejectsReversedCue() {
        #expect(throws: NativeError.self) {
            try CaptionParser.parse("00:02.000 --> 00:01.000\nDemo")
        }
    }

    struct FixtureCredential: CaptionCredential {
        let grantedScopes: Set<String> = ["https://www.googleapis.com/auth/youtube.force-ssl"]
        func accessToken(forceRefresh: Bool) async throws -> String { forceRefresh ? "fixture-renewed" : "fixture-initial" }
    }

    struct FixtureTransport: CaptionTransport {
        func send(_ request: URLRequest) async throws -> (Data, Int) {
            #expect(request.url?.host == "www.googleapis.com")
            #expect(request.url?.query == "tfmt=vtt")
            let renewed = request.value(forHTTPHeaderField: "Authorization") == "Bearer fixture-renewed"
            return (Data("WEBVTT\n".utf8), renewed ? 200 : 401)
        }
    }

    @Test func retriesOnceThroughInjectedTransport() async throws {
        let client = CaptionClient(transport: FixtureTransport(), session: FixtureCredential())
        let text = try await client.captionText("demo-track")
        #expect(text == "WEBVTT\n")
    }
}
