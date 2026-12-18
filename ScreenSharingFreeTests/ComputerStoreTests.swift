import Foundation
import XCTest
@testable import ScreenVan

@MainActor
final class ComputerStoreTests: XCTestCase {
    func testSaveUpdateAndDeletePersist() throws {
        let suite = "ComputerStoreTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let store = ComputerStore(defaults: defaults)
        var computer = Computer(name: "Mac", host: "mac.local", username: "user")
        store.save(computer)
        computer.host = "new.local"
        store.save(computer)

        let restored = ComputerStore(defaults: defaults)
        XCTAssertEqual(restored.computers, [computer])
        restored.delete(at: IndexSet(integer: 0))
        XCTAssertTrue(ComputerStore(defaults: defaults).computers.isEmpty)
    }

    func testInvalidSavedDataReportsError() throws {
        let suite = "ComputerStoreTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(Data("invalid".utf8), forKey: "savedComputers")

        let store = ComputerStore(defaults: defaults)
        XCTAssertNotNil(store.errorMessage)
    }

    func testLicenseDocumentsAreBundledAndReadable() throws {
        for document in LicenseDocument.all {
            let content = try document.contents()
            XCTAssertFalse(content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, document.title)
        }
    }
}
