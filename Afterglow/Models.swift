import SwiftUI
import Observation
import ImageIO

struct LifeCover: Identifiable, Codable, Hashable {
    var id = UUID()
    var title: String
    var note: String
    var mood: Mood
    var style: CoverStyle
    var date: Date = .now
    var photoName: String
    var isBundled: Bool = false

    static let inspiration = LifeCover(
        title: "A little\nmore alive.", note: "Somewhere I wanted to stay.",
        mood: .golden, style: .editorial, photoName: "Lake", isBundled: true
    )
}

enum Mood: String, CaseIterable, Codable, Identifiable {
    case golden = "Golden", slow = "Slow", wild = "Wild", loved = "Loved", electric = "Electric"
    var id: String { rawValue }
    var symbol: String {
        switch self {
        case .golden: "sun.max"
        case .slow: "water.waves"
        case .wild: "leaf"
        case .loved: "heart"
        case .electric: "bolt"
        }
    }
}

enum CoverStyle: String, CaseIterable, Codable, Identifiable {
    case editorial = "The Editorial", postcard = "The Postcard", film = "The Film"
    var id: String { rawValue }
    var subtitle: String {
        switch self {
        case .editorial: "Your life, in print."
        case .postcard: "Wish you were here."
        case .film: "A scene worth keeping."
        }
    }
    var asset: String {
        switch self {
        case .editorial: "Lake"
        case .postcard: "Mist"
        case .film: "Forest"
        }
    }
    var sampleTitle: String {
        switch self {
        case .editorial: "A little\nmore alive."
        case .postcard: "Nowhere else\nI'd rather be."
        case .film: "The art of\ngetting lost."
        }
    }
}

@MainActor @Observable
final class CoverCollection {
    private(set) var covers: [LifeCover] = []
    private(set) var errorMessage: String?
    let directory: URL
    private let fileManager: FileManager

    init(directory: URL? = nil, fileManager: FileManager = .default) {
        self.fileManager = fileManager
        let support = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let testing = ProcessInfo.processInfo.arguments.contains("--uitesting")
        var storage = support.appending(path: testing ? "AfterglowUITests" : "Afterglow", directoryHint: .isDirectory)
        if testing, let value = ProcessInfo.processInfo.environment["AFTERGLOW_UI_TEST_COLLECTION"],
           let sessionID = UUID(uuidString: value) {
            storage.append(path: sessionID.uuidString, directoryHint: .isDirectory)
        }
        self.directory = directory ?? storage
        do {
            try fileManager.createDirectory(at: self.directory, withIntermediateDirectories: true)
            let index = self.directory.appending(path: "collection.json")
            if fileManager.fileExists(atPath: index.path) {
                covers = try JSONDecoder().decode([LifeCover].self, from: Data(contentsOf: index))
            }
        } catch {
            errorMessage = "Your collection couldn’t be opened. Your saved files haven’t been changed."
        }
    }

    func image(for cover: LifeCover) -> UIImage? {
        if cover.isBundled { return UIImage(named: cover.photoName) }
        return UIImage(contentsOfFile: directory.appending(path: cover.photoName).path)
    }

    func thumbnail(for cover: LifeCover, maxPixelSize: Int) -> UIImage? {
        if cover.isBundled { return UIImage(named: cover.photoName) }
        guard let data = try? Data(contentsOf: directory.appending(path: cover.photoName)) else { return nil }
        return downsamplePhoto(data, maxPixelSize: maxPixelSize)
    }

    @discardableResult
    func save(title: String, note: String, mood: Mood, style: CoverStyle, image: UIImage) throws -> LifeCover {
        // Never replace an unreadable index with a new, empty collection.
        guard errorMessage == nil else { throw CocoaError(.fileReadCorruptFile) }
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let data = image.jpegData(compressionQuality: 0.88) else {
            throw CocoaError(.fileWriteInvalidFileName)
        }
        let cover = LifeCover(title: String(trimmed.prefix(70)), note: String(note.prefix(100)), mood: mood, style: style, photoName: "\(UUID().uuidString).jpg")
        let photoURL = directory.appending(path: cover.photoName)
        try data.write(to: photoURL, options: .atomic)
        let updated = [cover] + covers
        do {
            try persist(updated)
        } catch {
            try? fileManager.removeItem(at: photoURL)
            throw error
        }
        covers = updated
        return cover
    }

    func delete(_ cover: LifeCover) throws {
        // Apply the same recovery protection as saving before touching any files.
        guard errorMessage == nil else { throw CocoaError(.fileReadCorruptFile) }
        guard let storedCover = covers.first(where: { $0.id == cover.id }) else { return }
        let updated = covers.filter { $0.id != cover.id }
        try persist(updated)
        covers = updated
        if !storedCover.isBundled {
            try? fileManager.removeItem(at: directory.appending(path: storedCover.photoName))
        }
    }

    private func persist(_ values: [LifeCover]) throws {
        let data = try JSONEncoder().encode(values)
        try data.write(to: directory.appending(path: "collection.json"), options: .atomic)
    }
}

func downsamplePhoto(_ data: Data, maxPixelSize: Int = 3000) -> UIImage? {
    guard let source = CGImageSourceCreateWithData(data as CFData, nil),
          let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixelSize,
            kCGImageSourceShouldCacheImmediately: true
          ] as CFDictionary) else { return nil }
    return UIImage(cgImage: cgImage)
}
