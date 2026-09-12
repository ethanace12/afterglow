import XCTest
import SwiftUI
import StoreKit
import StoreKitTest
@testable import Afterglow

@MainActor
final class AfterglowTests: XCTestCase {
    private func temporaryDirectory() -> URL {
        FileManager.default.temporaryDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)
    }
    private func sampleImage() -> UIImage {
        UIGraphicsImageRenderer(size: CGSize(width: 80, height: 100)).image { ctx in
            UIColor.orange.setFill()
            ctx.fill(CGRect(x: 0, y: 0, width: 80, height: 100))
        }
    }

    func testSaveReloadAndDeletePreservesCollectionAndPhoto() throws {
        let directory = temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let collection = CoverCollection(directory: directory)
        let cover = try collection.save(title: "  A golden day  ", note: "My memory", mood: .golden, style: .editorial, image: sampleImage())
        XCTAssertEqual(cover.title, "A golden day")
        let reopened = CoverCollection(directory: directory)
        XCTAssertEqual(reopened.covers, [cover])
        XCTAssertNotNil(reopened.image(for: cover))
        try reopened.delete(cover)
        XCTAssertTrue(CoverCollection(directory: directory).covers.isEmpty)
        XCTAssertFalse(FileManager.default.fileExists(atPath: directory.appending(path: cover.photoName).path))
    }

    func testBlankHeadlineDoesNotWriteFiles() throws {
        let directory = temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let collection = CoverCollection(directory: directory)
        XCTAssertThrowsError(try collection.save(title: " \n ", note: "", mood: .slow, style: .film, image: sampleImage()))
        XCTAssertTrue(collection.covers.isEmpty)
        XCTAssertTrue(try FileManager.default.contentsOfDirectory(atPath: directory.path).isEmpty)
    }

    func testCorruptIndexIsNeverOverwritten() throws {
        let directory = temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let corrupt = Data("not valid JSON".utf8)
        let index = directory.appending(path: "collection.json")
        try corrupt.write(to: index)
        let collection = CoverCollection(directory: directory)
        XCTAssertNotNil(collection.errorMessage)
        XCTAssertThrowsError(try collection.save(title: "New", note: "", mood: .loved, style: .editorial, image: sampleImage()))
        XCTAssertEqual(try Data(contentsOf: index), corrupt)
    }

    func testPhotoImportBoundsResolutionAndRejectsBadData() throws {
        let image = UIGraphicsImageRenderer(size: CGSize(width: 2400, height: 1200)).image { ctx in
            UIColor.green.setFill(); ctx.fill(CGRect(x: 0, y: 0, width: 2400, height: 1200))
        }
        let result = try XCTUnwrap(downsamplePhoto(try XCTUnwrap(image.jpegData(compressionQuality: 0.8)), maxPixelSize: 1000))
        XCTAssertEqual(result.cgImage?.width, 1000)
        XCTAssertEqual(result.cgImage?.height, 500)
        XCTAssertNil(downsamplePhoto(Data("broken photo".utf8)))
    }

    func testDeleteCannotOverwriteAnUnreadableCollection() throws {
        let directory = temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let original = CoverCollection(directory: directory)
        let cover = try original.save(title: "Keep me", note: "", mood: .golden, style: .editorial, image: sampleImage())
        let index = directory.appending(path: "collection.json")
        let corrupt = Data("unreadable collection".utf8)
        try corrupt.write(to: index)
        let reopened = CoverCollection(directory: directory)
        XCTAssertThrowsError(try reopened.delete(cover))
        XCTAssertEqual(try Data(contentsOf: index), corrupt)
        XCTAssertNotNil(reopened.image(for: cover))
    }

    func testDeletingUnknownCoverDoesNotRemoveAnotherCoversPhoto() throws {
        let directory = temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let collection = CoverCollection(directory: directory)
        let cover = try collection.save(title: "Keep me", note: "", mood: .slow, style: .editorial, image: sampleImage())
        var unknownCover = cover
        unknownCover.id = UUID()
        try collection.delete(unknownCover)
        XCTAssertEqual(CoverCollection(directory: directory).covers, [cover])
        XCTAssertNotNil(collection.image(for: cover))
    }

    func testFailedIndexWriteRollsBackNewPhoto() throws {
        let directory = temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let collection = CoverCollection(directory: directory)
        try FileManager.default.createDirectory(at: directory.appending(path: "collection.json"), withIntermediateDirectories: false)
        XCTAssertThrowsError(try collection.save(title: "Not saved", note: "", mood: .slow, style: .editorial, image: sampleImage()))
        XCTAssertTrue(collection.covers.isEmpty)
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: directory.path), ["collection.json"])
    }

    func testDeleteUsesTheStoredPhotoForTheMatchingCover() throws {
        let directory = temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let collection = CoverCollection(directory: directory)
        let first = try collection.save(title: "First", note: "", mood: .slow, style: .editorial, image: sampleImage())
        let second = try collection.save(title: "Second", note: "", mood: .golden, style: .editorial, image: sampleImage())
        var staleCopy = first
        staleCopy.photoName = second.photoName
        try collection.delete(staleCopy)
        XCTAssertEqual(CoverCollection(directory: directory).covers, [second])
        XCTAssertNotNil(collection.image(for: second))
        XCTAssertNil(collection.image(for: first))
    }

    func testAllStylesExportAtPromisedPixelDimensions() throws {
        for style in CoverStyle.allCases {
            let cover = LifeCover(title: "Small moments", note: "A memory", mood: .golden, style: style, photoName: "")
            for scale: CGFloat in [3, 6] {
                let renderer = ImageRenderer(content: CoverArtwork(cover: cover, image: sampleImage()).frame(width: 360, height: 360 / 0.77))
                renderer.scale = scale
                let result = try XCTUnwrap(renderer.uiImage)
                XCTAssertEqual(result.cgImage?.width, Int(360 * scale))
                XCTAssertGreaterThan(result.cgImage?.height ?? 0, Int(360 * scale))
            }
        }
    }

    func testSubscriptionPurchaseRestoreAndExpiration() async throws {
        let url = try XCTUnwrap(Bundle(for: Self.self).url(forResource: "Afterglow", withExtension: "storekit"))
        let session = try SKTestSession(contentsOf: url)
        session.resetToDefaultState()
        session.disableDialogs = true
        session.clearTransactions()
        defer {
            session.resetToDefaultState()
            session.clearTransactions()
        }
        let store = MembershipStore()
        await store.start()
        XCTAssertEqual(store.products.count, 2)
        let yearly = try XCTUnwrap(store.products.first { $0.id == MembershipStore.yearlyID })
        XCTAssertEqual(yearly.price, Decimal(string: "14.99"))
        let monthly = try XCTUnwrap(store.products.first { $0.id == MembershipStore.monthlyID })
        XCTAssertEqual(monthly.price, Decimal(string: "2.99"))
        do {
            _ = try await session.buyProduct(identifier: MembershipStore.yearlyID)
        } catch {
            // iOS 26.5 denies SKTestSession mutations in this environment. The UI
            // purchase test still exercises the real, local StoreKit confirmation.
            if String(describing: error) == "notEntitled" {
                throw XCTSkip("Simulator denies StoreKit test-session mutations; run expiration/refund checks on a supported runtime. Purchase and restore are covered separately through the UI.")
            }
            throw error
        }
        await store.refreshEntitlements()
        XCTAssertTrue(store.isPlus)
        let reopened = MembershipStore()
        await reopened.refreshEntitlements()
        XCTAssertTrue(reopened.isPlus, "Verified entitlement must survive app/store recreation")
        await reopened.refreshEntitlements()
        XCTAssertTrue(reopened.isPlus)
        try session.expireSubscription(productIdentifier: MembershipStore.yearlyID)
        await reopened.refreshEntitlements()
        XCTAssertFalse(reopened.isPlus)
    }
}
