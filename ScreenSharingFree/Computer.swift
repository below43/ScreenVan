import Foundation
import Observation

struct Computer: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var host: String
    var port: UInt16 = 5900
    var username: String
}

@MainActor
@Observable
final class ComputerStore {
    private(set) var computers: [Computer] = []
    private let defaults: UserDefaults
    private let key = "savedComputers"
    var errorMessage: String?

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        guard let data = defaults.data(forKey: key) else { return }
        do {
            computers = try JSONDecoder().decode([Computer].self, from: data)
        } catch {
            errorMessage = "Couldn't load saved computers: \(error.localizedDescription)"
        }
    }

    func save(_ computer: Computer) {
        var updated = computers
        if let index = updated.firstIndex(where: { $0.id == computer.id }) {
            updated[index] = computer
        } else {
            updated.append(computer)
        }
        persist(updated)
    }

    func delete(at offsets: IndexSet) {
        var updated = computers
        updated.remove(atOffsets: offsets)
        persist(updated)
    }

    private func persist(_ updated: [Computer]) {
        do {
            let data = try JSONEncoder().encode(updated)
            defaults.set(data, forKey: key)
            computers = updated
        } catch {
            errorMessage = "Couldn't save computers: \(error.localizedDescription)"
        }
    }
}
