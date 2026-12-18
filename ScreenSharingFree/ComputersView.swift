import SwiftUI

struct ComputersView: View {
    @State private var store = ComputerStore()
    @State private var editor: Editor?

    private struct Editor: Identifiable {
        let id = UUID()
        var computer: Computer?
    }

    var body: some View {
        NavigationStack {
            List {
                if store.computers.isEmpty {
                    ContentUnavailableView(
                        "No Macs Yet",
                        systemImage: "desktopcomputer",
                        description: Text("Add a Mac with Screen Sharing enabled to get started.")
                    )
                    .listRowBackground(Color.clear)
                } else {
                    Section("Saved Macs") {
                        ForEach(store.computers) { computer in
                            NavigationLink {
                                ConnectView(computer: computer)
                            } label: {
                                HStack(spacing: 14) {
                                    Image(systemName: "desktopcomputer")
                                        .font(.title2)
                                        .foregroundStyle(.tint)
                                        .frame(width: 36)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(computer.name)
                                        Text(computer.host)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                .padding(.vertical, 4)
                            }
                            .contextMenu {
                                Button("Edit", systemImage: "pencil") {
                                    editor = Editor(computer: computer)
                                }
                            }
                            .swipeActions(edge: .leading) {
                                Button("Edit", systemImage: "pencil") {
                                    editor = Editor(computer: computer)
                                }
                                .tint(.blue)
                            }
                        }
                        .onDelete(perform: store.delete)
                    }
                }

                Section("Getting Started") {
                    Label("Enable Screen Sharing on your Mac in System Settings > General > Sharing.", systemImage: "info.circle")
                    Label("Connect over a trusted network or VPN.", systemImage: "lock.shield")
                }
                .font(.footnote)
                .foregroundStyle(.secondary)
            }
            .navigationTitle("ScreenVan")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    NavigationLink {
                        AboutView()
                    } label: {
                        Label("About ScreenVan", systemImage: "info.circle")
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Add Mac", systemImage: "plus") {
                        editor = Editor()
                    }
                }
            }
            .sheet(item: $editor) { editor in
                ComputerEditor(computer: editor.computer) { computer in
                    store.save(computer)
                }
            }
            .alert("Saved Computers", isPresented: Binding(
                get: { store.errorMessage != nil },
                set: { if !$0 { store.errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) { store.errorMessage = nil }
            } message: {
                Text(store.errorMessage ?? "")
            }
        }
    }
}

private struct ComputerEditor: View {
    @Environment(\.dismiss) private var dismiss
    private let original: Computer?
    private let onSave: (Computer) -> Void
    @State private var name: String
    @State private var host: String
    @State private var port: String
    @State private var username: String

    init(computer: Computer?, onSave: @escaping (Computer) -> Void) {
        original = computer
        self.onSave = onSave
        _name = State(initialValue: computer?.name ?? "")
        _host = State(initialValue: computer?.host ?? "")
        _port = State(initialValue: computer.map { String($0.port) } ?? "5900")
        _username = State(initialValue: computer?.username ?? "")
    }

    private var valid: Bool {
        !host.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !username.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && UInt16(port).map { $0 > 0 } == true
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Name (optional)", text: $name)
                    TextField("Hostname or IP address", text: $host)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)
                    TextField("Port", text: $port)
                        .keyboardType(.numberPad)
                } header: {
                    Text("Mac")
                } footer: {
                    Text("Use the Mac's local hostname or IP address. The default Screen Sharing port is 5900.")
                }
                Section {
                    TextField("Username", text: $username)
                        .textContentType(.username)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                } header: {
                    Text("Mac Account")
                } footer: {
                    Text("Your password is requested when you connect and is not saved by this app.")
                }
            }
            .navigationTitle(original == nil ? "Add Mac" : "Edit Mac")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        guard let portNumber = UInt16(port), portNumber > 0 else { return }
                        let address = host.trimmingCharacters(in: .whitespacesAndNewlines)
                        let label = name.trimmingCharacters(in: .whitespacesAndNewlines)
                        onSave(Computer(
                            id: original?.id ?? UUID(),
                            name: label.isEmpty ? address : label,
                            host: address,
                            port: portNumber,
                            username: username.trimmingCharacters(in: .whitespacesAndNewlines)
                        ))
                        dismiss()
                    }
                    .disabled(!valid)
                }
            }
        }
    }
}
