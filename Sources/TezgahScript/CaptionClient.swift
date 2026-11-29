import Foundation

protocol CaptionCredential {
    var grantedScopes: Set<String> { get }
    func accessToken(forceRefresh: Bool) async throws -> String
}

protocol CaptionTransport {
    func send(_ request: URLRequest) async throws -> (Data, Int)
}

struct URLSessionCaptionTransport: CaptionTransport {
    let session: URLSession
    func send(_ request: URLRequest) async throws -> (Data, Int) {
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw NativeError.message("Expected an HTTP response.")
        }
        return (data, http.statusCode)
    }
}

struct CaptionClient {
    let transport: CaptionTransport
    var session: CaptionCredential?
    func captionText(_ track: String) async throws -> String {
        guard let session, track.range(of:"^[A-Za-z0-9_-]{1,300}$",options:.regularExpression) != nil else { throw NativeError.message("Altyazı indirme için sahip hesabı gerekli.") }
        if !session.grantedScopes.contains("https://www.googleapis.com/auth/youtube.force-ssl") { throw NativeError.message("Altyazı okuma iznini yeniden verin.") }
        guard let url = URL(string:"https://www.googleapis.com/youtube/v3/captions/"+track+"?tfmt=vtt") else { throw NativeError.message("Altyazı adresi geçersiz.") }
        var request = URLRequest(url:url);request.httpMethod = "GET"
        request.setValue("Bearer "+(try await session.accessToken(forceRefresh: false)),forHTTPHeaderField:"Authorization")
        var (data,code) = try await transport.send(request)
        if code == 401 {
            request.setValue("Bearer "+(try await session.accessToken(forceRefresh:true)),forHTTPHeaderField:"Authorization")
            (data,code) = try await transport.send(request)
        }
        guard code == 200,data.count<=10_000_000,let text = String(data:data,encoding:.utf8) else { throw NativeError.message("Caption download failed (HTTP \(code)). Verify ownership and authorization.") }
        return text
    }
}

