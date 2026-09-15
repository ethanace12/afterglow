import XCTest
import SwiftUI
@testable import Afterglow

@MainActor
final class EditionsTests: XCTestCase {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/New_York")!
        return calendar
    }

    private func cover(_ year: Int, _ month: Int, _ day: Int, mood: Mood = .golden) -> LifeCover {
        LifeCover(title: "A moment worth keeping", note: "A small story.", mood: mood, style: .editorial,
                  date: calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12))!,
                  photoName: "Lake", isBundled: true)
    }

    func testMonthsSeparateYearsAndSortMomentsChronologically() {
        let first = cover(2025, 9, 30)
        let last = cover(2026, 9, 15)
        let middle = cover(2026, 9, 1)
        let editions = CoverEdition.make(from: [last, first, middle], calendar: calendar)
        XCTAssertEqual(editions.count, 2)
        XCTAssertEqual(editions[0].covers.map(\.id), [middle.id, last.id])
        XCTAssertEqual(editions[1].covers.map(\.id), [first.id])
        XCTAssertTrue(CoverEdition.make(from: [], calendar: calendar).isEmpty)
    }

    func testMonthBoundaryUsesLocalCalendarAndSurvivesDST() {
        let date = ISO8601DateFormatter().date(from: "2026-04-01T02:00:00Z")!
        var nearBoundary = cover(2026, 4, 1)
        nearBoundary.date = date // Still March 31 in New York.
        let march = cover(2026, 3, 1)
        let april = cover(2026, 4, 1)
        let editions = CoverEdition.make(from: [nearBoundary, april, march], calendar: calendar)
        XCTAssertEqual(editions.count, 2)
        XCTAssertEqual(editions[1].covers.map(\.id), [march.id, nearBoundary.id])
    }

    func testHighlightsKeepLatestSixButMoodCountsUseWholeMonth() {
        let covers = (1...9).map { cover(2026, 9, $0, mood: $0 <= 3 ? .slow : .loved) }
        let edition = CoverEdition.make(from: covers.reversed(), calendar: calendar)[0]
        XCTAssertEqual(edition.highlights.map(\.id), Array(covers.suffix(6)).map(\.id))
        XCTAssertEqual(edition.moods.map(\.count), [3, 6])
        let afterDeletion = CoverEdition.make(from: Array(covers.dropLast()), calendar: calendar)[0]
        XCTAssertFalse(afterDeletion.highlights.contains { $0.id == covers.last!.id })
        XCTAssertEqual(afterDeletion.moods.map(\.count), [3, 5])
    }

    func testPosterExportDimensionsForEveryLayout() throws {
        for count in 1...6 {
            let edition = CoverEdition.make(from: (1...count).map { cover(2026, 9, $0) }, calendar: calendar)[0]
            for scale: CGFloat in [3, 6] {
                let renderer = ImageRenderer(content: EditionPoster(edition: edition, image: { _ in UIImage(named: "Lake") })
                    .frame(width: 360, height: 480))
                renderer.scale = scale
                let image = try XCTUnwrap(renderer.uiImage)
                XCTAssertEqual(image.cgImage?.width, Int(360 * scale))
                XCTAssertEqual(image.cgImage?.height, Int(480 * scale))
            }
        }
    }

    func testCollectionThumbnailsAreBoundedAndMissingPhotosStayMissing() throws {
        let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let collection = CoverCollection(directory: directory)
        let image = UIGraphicsImageRenderer(size: CGSize(width: 1800, height: 2400)).image { context in
            UIColor.orange.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 1800, height: 2400))
        }
        let saved = try collection.save(title: "Keep me", note: "", mood: .slow, style: .editorial, image: image)
        let thumbnail = try XCTUnwrap(collection.thumbnail(for: saved, maxPixelSize: 900))
        XCTAssertEqual(thumbnail.cgImage?.height, 900)
        XCTAssertEqual(thumbnail.cgImage?.width, 675)
        XCTAssertEqual(collection.covers, [saved])
        try FileManager.default.removeItem(at: directory.appending(path: saved.photoName))
        XCTAssertNil(collection.thumbnail(for: saved, maxPixelSize: 900))
    }
}
