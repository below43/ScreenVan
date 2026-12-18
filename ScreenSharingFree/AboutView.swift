import SwiftUI

struct LicenseDocument: Identifiable {
    let title: String
    let file: String
    var id: String { file }

    static let all: [LicenseDocument] = [
        .init(title: "rootshellVNC", file: "rootshell-vnc-license"),
        .init(title: "BigInt", file: "bigint-license"),
        .init(title: "Swift Atomics", file: "swift-atomics-license"),
        .init(title: "Swift Collections", file: "swift-collections-license"),
        .init(title: "SwiftNIO", file: "swift-nio-license"),
        .init(title: "SwiftNIO Notices", file: "swift-nio-notice"),
        .init(title: "llhttp", file: "llhttp-license"),
        .init(title: "SwiftNIO SSL", file: "swift-nio-ssl-license"),
        .init(title: "SwiftNIO SSL Notices", file: "swift-nio-ssl-notice"),
        .init(title: "BoringSSL", file: "boringssl-license"),
        .init(title: "SwiftNIO Transport Services", file: "swift-nio-transport-services-license"),
        .init(title: "Swift System", file: "swift-system-license")
    ]

    func contents(bundle: Bundle = .main) throws -> String {
        guard let url = bundle.url(forResource: file, withExtension: "txt") else {
            throw CocoaError(.fileNoSuchFile)
        }
        return try String(contentsOf: url, encoding: .utf8)
    }
}

struct AboutView: View {
    var body: some View {
        List {
            Section("ScreenVan") {
                if let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String {
                    LabeledContent("Version", value: version)
                }
                Text("View and control your Mac from iPhone or iPad.")
                    .foregroundStyle(.secondary)
            }
            Section {
                ForEach(LicenseDocument.all) { document in
                    NavigationLink(document.title) {
                        LicenseView(document: document)
                    }
                }
            } header: {
                Text("Open Source Licenses")
            } footer: {
                Text("ScreenVan uses open-source software. Select a component to read its license or notices.")
            }
        }
        .navigationTitle("About")
    }
}

private struct LicenseView: View {
    let document: LicenseDocument
    @State private var content: String?
    @State private var error: String?

    var body: some View {
        ScrollView {
            if let content {
                Text(verbatim: content)
                    .font(.system(.footnote, design: .monospaced))
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
            } else if let error {
                ContentUnavailableView(
                    "License Unavailable",
                    systemImage: "exclamationmark.triangle",
                    description: Text(error)
                )
            }
        }
        .navigationTitle(document.title)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            do {
                content = try document.contents()
            } catch {
                self.error = "Unable to load \(document.title): \(error.localizedDescription)"
            }
        }
    }
}
