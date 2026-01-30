import Bencode
import Foundation

protocol Torrent: Sendable {
    var infoHash: String { get }
}

// MARK: Single file torrent

public struct SingleFileTorrent: Torrent {
    public let announce: String
    public let announceList: [[String]]?
    public let comment: String?
    public let creationDate: Int?
    public let createdBy: String?
    public let length: Int
    public let name: String
    public let pieceLength: Int
    public let pieces: Data
    public let isPrivate: Bool?
    public let encoding: String?
    public let infoHash: String

    public init(path: String) async throws {
        // read torrent file
        let url = URL(fileURLWithPath: path)
        let bencode: Bencode? = try await Bencode(file: url)

        // MARK: Mandatory members

        guard case .string(let announceData)? = bencode?["announce"],
            let announceString = String(data: announceData, encoding: .utf8)
        else {
            throw MetadataError.invalidFormat("Missing or invalid announce string.")
        }

        self.announce = announceString

        guard let infoDict = bencode?["info"] else {
            throw MetadataError.missingInfoDict
        }

        guard let infoDictHash = infoDict.hexHashed else {
            throw MetadataError.cantHashInfoDict
        }

        self.infoHash = infoDictHash

        guard case .string(let nameData)? = infoDict["name"],
            let nameString = String(data: nameData, encoding: .utf8)
        else {
            throw MetadataError.invalidFormat("Missing or invalid name string.")
        }

        self.name = nameString

        guard case .int(let lengthInt)? = infoDict["length"] else {
            throw MetadataError.invalidFormat("Missing or invalid length number.")
        }

        self.length = lengthInt

        guard case .int(let pieceLengthInt) = infoDict["piece length"] else {
            throw MetadataError.invalidFormat("Missing or invalid piece length number.")
        }

        self.pieceLength = pieceLengthInt

        guard case .string(let piecesData) = infoDict["pieces"] else {
            throw MetadataError.invalidFormat("Missing or invalid pieces data.")
        }

        self.pieces = piecesData

        // MARK: Optional members

        self.announceList = {
            guard case .list(let announceListData)? = bencode?["announce-list"] else {
                return nil
            }

            return announceListData.compactMap { tierBencode in
                guard case .list(let tierValues) = tierBencode else { return nil }
                let tierStrings = tierValues.compactMap { value -> String? in
                    guard case .string(let data) = value else { return nil }
                    return String(data: data, encoding: .utf8)
                }
                return tierStrings.isEmpty ? nil : tierStrings
            }
        }()

        if case .string(let commentData)? = bencode?["comment"] {
            self.comment = String(data: commentData, encoding: .utf8)
        } else {
            self.comment = nil
        }

        if case .string(let createdByData)? = bencode?["created by"] {
            self.createdBy = String(data: createdByData, encoding: .utf8)
        } else {
            self.createdBy = nil
        }

        if case .int(let creationDateData)? = bencode?["creation date"] {
            self.creationDate = creationDateData
        } else {
            self.creationDate = nil
        }

        if case .int(let isPrivateData)? = infoDict["private"] {
            switch isPrivateData {
            case 1: self.isPrivate = true
            case 0: self.isPrivate = false
            default: self.isPrivate = nil
            }
        } else {
            self.isPrivate = nil
        }

        if case .string(let encodingData)? = bencode?["encoding"] {
            self.encoding = String(data: encodingData, encoding: .utf8)
        } else {
            self.encoding = nil
        }
    }
}

// MARK: Multi file torrent

public struct MultiFileTorrent: Torrent {
    public let announce: String
    public let announceList: [[String]]?
    public let comment: String?
    public let creationDate: Int?
    public let createdBy: String?
    public let name: String
    public let pieceLength: Int
    public let pieces: Data
    public let isPrivate: Bool?
    public let encoding: String?
    public let infoHash: String
    public let files: [(path: [String], length: Int)]

    public init(path: String) async throws {
        // read torrent file
        let url = URL(fileURLWithPath: path)
        let bencode: Bencode? = try await Bencode(file: url)

        // MARK: Mandatory members

        guard case .string(let announceData)? = bencode?["announce"],
            let announceString = String(data: announceData, encoding: .utf8)
        else {
            throw MetadataError.invalidFormat("Missing or invalid announce string.")
        }

        self.announce = announceString

        guard let infoDict = bencode?["info"] else {
            throw MetadataError.missingInfoDict
        }

        guard let infoDictHash = infoDict.hexHashed else {
            throw MetadataError.cantHashInfoDict
        }

        self.infoHash = infoDictHash

        guard case .string(let nameData)? = infoDict["name"],
            let nameString = String(data: nameData, encoding: .utf8)
        else {
            throw MetadataError.invalidFormat("Missing or invalid name string.")
        }

        self.name = nameString

        guard case .int(let pieceLengthInt) = infoDict["piece length"] else {
            throw MetadataError.invalidFormat("Missing or invalid piece length number.")
        }

        self.pieceLength = pieceLengthInt

        guard case .string(let piecesData) = infoDict["pieces"] else {
            throw MetadataError.invalidFormat("Missing or invalid pieces data.")
        }

        self.pieces = piecesData

        self.files = try {
            var result: [(path: [String], length: Int)] = []
            guard case .list(let filesData)? = infoDict["files"] else {
                throw MetadataError.invalidFormat("Missing files list.")
            }

            for dict in filesData {
                guard case .int(let length) = dict["length"] else { continue }
                let paths = dict["path"]
                guard case .list(let pathList) = paths else { continue }
                let pathStrings = pathList.compactMap { value -> String? in
                    guard case .string(let data) = value else { return nil }
                    return String(data: data, encoding: .utf8)
                }
                result.append((path: pathStrings, length: length))
            }
            return result
        }()

        // MARK: Optional members

        self.announceList = {
            guard case .list(let announceListData)? = bencode?["announce-list"] else {
                return nil
            }

            return announceListData.compactMap { tierBencode in
                guard case .list(let tierValues) = tierBencode else { return nil }
                let tierStrings = tierValues.compactMap { value -> String? in
                    guard case .string(let data) = value else { return nil }
                    return String(data: data, encoding: .utf8)
                }
                return tierStrings.isEmpty ? nil : tierStrings
            }
        }()

        if case .string(let commentData)? = bencode?["comment"] {
            self.comment = String(data: commentData, encoding: .utf8)
        } else {
            self.comment = nil
        }

        if case .string(let createdByData)? = bencode?["created by"] {
            self.createdBy = String(data: createdByData, encoding: .utf8)
        } else {
            self.createdBy = nil
        }

        if case .int(let creationDateData)? = bencode?["creation date"] {
            self.creationDate = creationDateData
        } else {
            self.creationDate = nil
        }

        if case .int(let isPrivateData)? = infoDict["private"] {
            switch isPrivateData {
            case 1: self.isPrivate = true
            case 0: self.isPrivate = false
            default: self.isPrivate = nil
            }
        } else {
            self.isPrivate = nil
        }

        if case .string(let encodingData)? = bencode?["encoding"] {
            self.encoding = String(data: encodingData, encoding: .utf8)
        } else {
            self.encoding = nil
        }
    }
}
