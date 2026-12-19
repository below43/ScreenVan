import SwiftUI
import rootshellVNC

struct ConnectView: View {
    let computer: Computer
    @Environment(\.displayScale) private var displayScale
    @State private var session = VNCSession(configuration: VNCConfiguration(videoQualityMode: .standard))
    @State private var keyboardCapture = VNCKeyboardCapture()
    @State private var password = ""
    @State private var matchDeviceDisplay = true
    @State private var displaySize: CGSize = .zero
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
            Section {
                Toggle("Match Device Display", isOn: $matchDeviceDisplay)
                    .disabled(connecting)
            } footer: {
                Text("Requests a virtual display sized to this device on supported Macs. Turn off to switch between the Mac's physical displays.")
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
        .background {
            GeometryReader { geometry in
                Color.clear
                    .onAppear { displaySize = geometry.size }
                    .onChange(of: geometry.size) { _, size in displaySize = size }
            }
            .ignoresSafeArea(.keyboard)
        }
        .navigationTitle(computer.name)
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(isPresented: $showingDesktop, onDismiss: disconnect) {
            RemoteDesktopView(
                session: session,
                keyboardCapture: keyboardCapture,
                hudMenuExtras: VNCHUDMenuExtras(display: {
                    RemoteDisplayMenu(session: session)
                })
            )
                .overlay(alignment: .topTrailing) {
                    if keyboardCapture.softwareKeyboardRequested {
                        Button {
                            keyboardCapture.softwareKeyboardRequested = false
                        } label: {
                            Image(systemName: "keyboard.chevron.compact.down")
                                .frame(width: 44, height: 44)
                                .background(.regularMaterial, in: Circle())
                        }
                        .accessibilityLabel("Hide Keyboard")
                        .padding()
                    }
                }
                .onAppear {
                    session.userDisconnectHandler = { showingDesktop = false }
                }
                .onDisappear {
                    session.userDisconnectHandler = nil
                    keyboardCapture.softwareKeyboardRequested = false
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
        session.configuration.displaySizingMode = matchDeviceDisplay ? .matchClient : .remoteDisplay
        if matchDeviceDisplay {
            session.updateRemoteDisplaySize(viewSize: displaySize, displayScale: displayScale)
        }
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

    private struct RemoteDisplayMenu: View {
        let session: VNCSession
        @State private var showingSwitchError = false

        var body: some View {
            if session.configuration.displaySizingMode == .remoteDisplay {
                Menu {
                    ForEach(Array(session.remoteDisplays.enumerated()), id: \.element.id) { index, display in
                        Button {
                            if !session.selectRemoteDisplay(id: display.id) {
                                showingSwitchError = true
                            }
                        } label: {
                            if display.id == session.selectedRemoteDisplayID {
                                Label("Display \(index + 1)", systemImage: "checkmark")
                            } else {
                                Text("Display \(index + 1)")
                            }
                        }
                        .disabled(display.id == session.selectedRemoteDisplayID)
                    }
                } label: {
                    Label("Switch Display", systemImage: "display")
                }
                .disabled(!session.canSelectRemoteDisplay)
                .alert("Couldn't Switch Display", isPresented: $showingSwitchError) {
                    Button("OK", role: .cancel) {}
                } message: {
                    Text("The display is no longer available. Try again.")
                }
            }
        }
    }
}
