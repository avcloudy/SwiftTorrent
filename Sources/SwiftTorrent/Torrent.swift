import Foundation
import Bencode

protocol Torrent: Sendable {
    var infoHash: String { get }
}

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
        
        guard case let .string(announceData)? = bencode?["announce"],
              let announceString = String(data: announceData, encoding: .utf8) else {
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
        
        guard case let .string(nameData)? = infoDict["name"],
              let nameString = String(data: announceData, encoding: .utf8) else {
            throw MetadataError.invalidFormat("Missing or invalid name string.")
        }
        
        self.name = nameString
        
        guard case let .int(lengthInt)? = infoDict["length"] else {
            throw MetadataError.invalidFormat("Missing or invalid length number.")
        }
        
        self.length = lengthInt
        
        guard case let .int(pieceLengthInt) = bencode?["piece length"] else {
            throw MetadataError.invalidFormat("Missing or invalid piece length number.")
        }
        
        self.pieceLength = pieceLengthInt
        
        guard case let .string(piecesData) = bencode?["pieces"] else {
            throw MetadataError.invalidFormat("Missing or invalid pieces data.")
        }
        
        self.pieces = piecesData
        
        // MARK: Optional members
        
        self.announceList = {
            guard case let .list(announceListData)? = bencode?["announce-list"] else {
                return nil
            }
            
            return announceListData.compactMap { tierBencode in
                guard case let .list(tierValues) = tierBencode else { return nil }
                let tierStrings = tierValues.compactMap { value -> String? in
                    guard case let .string(data) = value else { return nil }
                    return String(data: data, encoding: .utf8)
                }
                return tierStrings.isEmpty ? nil : tierStrings
            }
        }()
        
        if case let .string(commentData)? = bencode?["comment"] {
            self.comment = String(data: commentData, encoding: .utf8)
        } else {
            self.comment = nil
        }
        
        if case let .string(createdByData)? = bencode?["created by"] {
            self.createdBy = String(data: createdByData, encoding: .utf8)
        } else {
            self.createdBy = nil
        }
        
        if case let .int(creationDateData)? = bencode?["creation date"] {
            self.creationDate = creationDateData
        } else {
            self.creationDate = nil
        }
        
        if case let .int(isPrivateData)? = infoDict["private"] {
            switch isPrivateData {
            case 1: self.isPrivate = true
            case 0: self.isPrivate = false
            default: self.isPrivate = nil
            }
        } else {
            self.isPrivate = nil
        }
        
        if case let .string(encodingData)? = bencode?["encoding"] {
            self.encoding = String(data: encodingData, encoding: .utf8)
        } else {
            self.encoding = nil
        }
    }
}
