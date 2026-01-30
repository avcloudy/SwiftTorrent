import Bencode
import Testing

@testable import SwiftTorrent

struct TorrentReadTests {
    @Test func ReadDebian() async throws {
        let testTorrent = try await SingleFileTorrent(
            path: "/Users/cloudy/Downloads/debian-13.3.0-amd64-DVD-1.iso.torrent")
        #expect(testTorrent.announce == "http://bttracker.debian.org:6969/announce")
        #expect(testTorrent.comment == "Debian CD from cdimage.debian.org")
        #expect(testTorrent.createdBy == "mktorrent 1.1")
        #expect(testTorrent.creationDate == 1_768_050_341)
        #expect(testTorrent.length == 3_925_868_544)
        #expect(testTorrent.name == "debian-13.3.0-amd64-DVD-1.iso")
        #expect(testTorrent.pieceLength == 262_144)
    }

    @Test func ReadFedora() async throws {
        let testTorrent = try await MultiFileTorrent(
            path: "/Users/cloudy/Downloads/Fedora-Workstation-Live-aarch64-43.torrent")
        #expect(testTorrent.announce == "http://torrent.fedoraproject.org:6969/announce")
        #expect(testTorrent.createdBy == "mktorrent 1.1")
        #expect(testTorrent.creationDate == 1_761_757_966)
        #expect(testTorrent.name == "Fedora-Workstation-Live-aarch64-43")
        #expect(testTorrent.pieceLength == 262_144)
        #expect(testTorrent.files[0].length == 1064)
        #expect(testTorrent.files[0].path == ["Fedora-Workstation-43-1.6-aarch64-CHECKSUM"])
        #expect(testTorrent.files[1].length == 2_566_119_424)
        #expect(testTorrent.files[1].path == ["Fedora-Workstation-Live-43-1.6.aarch64.iso"])
    }
}
