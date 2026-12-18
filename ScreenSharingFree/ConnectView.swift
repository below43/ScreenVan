import SwiftUI
import rootshellVNC

struct ConnectView: View {
    let computer: Computer
    @State private var session = VNCSession(configuration: VNCConfiguration(videoQualityMode: .standard))
    @State private var password = ""
    @State private var connecting = false
    @State private var showingDesktop = false
    @State private var errorMessage: String?
    @State private var connectTask: Task<Void, Never>?

    var body: some View {
        Form {
            Section("Mac") {
                LabeledContent("Address", value: "\(computer.host):\(computer.port)")
                LabeledContent("Account", value: computer.username)
            }
            Section("Password") {
                SecureField("Mac account password", text: $password)
                    .textContentType(.password)
                    .onSubmit(connect)
                Text("Your password is not saved by this app.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            if let errorMessage {
                Section {
                    Label(errorMessage, systemImage: "exclamationmark.triangle")
                        .foregroundStyle(.red)
                }
            }
            Section {
                Button(action: connect) {
                    HStack {
                        Spacer()
                        if connecting {
                            ProgressView()
                            Text("Connecting…")
                        } else {
                            Text("Connect")
                                .fontWeight(.semibold)
                        }
                        Spacer()
                    }
                }
                .disabled(connecting || password.isEmpty)
            }
        }
        .navigationTitle(computer.name)
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(isPresented: $showingDesktop, onDismiss: disconnect) {
            NavigationStack {
                RemoteDesktopView(session: session)
                    .navigationTitle(computer.name)
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Disconnect") {
                                showingDesktop = false
                            }
                        }
                    }
            }
        }
        .onChange(of: session.connectionState) { _, state in
            if case .failed(let reason) = state {
                errorMessage = reason
                showingDesktop = false
            }
        }
        .onDisappear {
            if !showingDesktop { disconnect() }
        }
    }

    private func connect() {
        guard !connecting, !password.isEmpty else { return }
        errorMessage = nil
        connecting = true
        let credentials = VNCCredentials(
            host: computer.host,
            port: computer.port,
            password: password,
            username: computer.username
        )
        connectTask = Task {
            do {
                try await session.connect(credentials: credentials)
                guard !Task.isCancelled else { return }
                password = ""
                connecting = false
                showingDesktop = true
            } catch is CancellationError {
                connecting = false
            } catch {
                connecting = false
                errorMessage = error.localizedDescription
            }
        }
    }

    private func disconnect() {
        connectTask?.cancel()
        connectTask = nil
        connecting = false
        password = ""
        session.disconnect()
    }
}
