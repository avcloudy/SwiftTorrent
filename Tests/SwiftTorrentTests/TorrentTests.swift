import Testing
@testable import swift-torrent
import Bencode

struct TorrentReadTests {
    @Test func ReadDebian() async throws {
        let testTorrent = try await SingleFileTorrent(path: "/Users/cloudy/Downloads/debian-13.3.0-amd64-DVD-1.iso.torrent")
        
        let announceExpected = "http://bttracker.debian.org:6969/announce"
        #expect(testTorrent.announce == announceExpected)
    }
    
}
