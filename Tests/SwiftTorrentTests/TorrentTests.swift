import Testing
@testable import SwiftTorrent
import Bencode

struct TorrentReadTests {
    @Test func ReadDebian() async throws {
        let testTorrent = try await SingleFileTorrent(path: "/Users/cloudy/Downloads/debian-13.3.0-amd64-DVD-1.iso.torrent")
        print(testTorrent.encoding)
        print(testTorrent.announceList)
        #expect(testTorrent.announce == "http://bttracker.debian.org:6969/announce")
        #expect(testTorrent.comment == "Debian CD from cdimage.debian.org")
        #expect(testTorrent.createdBy == "mktorrent 1.1")
        #expect(testTorrent.creationDate == 1_768_050_341)
        #expect(testTorrent.length == 3_925_868_544)
        #expect(testTorrent.name == "debian-13.3.0-amd64-DVD-1.iso")
        #expect(testTorrent.pieceLength == 262_144)
    }
}
