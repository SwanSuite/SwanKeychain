import Security
import SwiftUI
import SwanKeychain

@main
struct SwanKeychainDemo: App {
    var body: some Scene {
        WindowGroup {
            SyncProbeView()
        }
    }
}

private struct SyncProbeView: View {
    private static let serviceID = "org.swansuite.SwanKeychainDemo.probe"
    private let accessGroup = Bundle.main.object(forInfoDictionaryKey: "SwanKeychainAccessGroup") as? String

    @State private var account = "sync-probe"
    @State private var synchronizable = true
    @State private var observedValue: String?
    @State private var status = "Ready"
    @State private var operation: Task<Void, Never>?
    @State private var activeAction: Action?

    var body: some View {
        NavigationStack {
            Form {
                Section("Record") {
                    TextField("Account", text: $account)
                    Toggle("Sync with iCloud", isOn: $synchronizable)
                }
                .disabled(operation != nil)

                Section("Actions") {
                    Button("Save New Value") { run(.save) }
                    Button("Read") { run(.read) }
                    Button("Wait for Change") { run(.wait) }
                    Button("Delete", role: .destructive) { run(.delete) }
                }
                .disabled(operation != nil || account.isEmpty || configuredGroup == nil)

                Section("Result") {
                    Text(configuredGroup == nil ? "Select a signing team in Xcode." : status)
                    if let observedValue {
                        Text(observedValue).monospaced()
                    }
                    if activeAction == .wait {
                        Button("Stop Waiting") { operation?.cancel() }
                    }
                }
            }
            .navigationTitle("Keychain Demo")
            #if os(macOS)
            .formStyle(.grouped)
            .frame(minWidth: 380, minHeight: 420)
            #endif
            .onChange(of: account) { _ in resetResult() }
            .onChange(of: synchronizable) { _ in resetResult() }
        }
    }

    private var configuredGroup: String? {
        guard let accessGroup, !accessGroup.isEmpty, !accessGroup.hasPrefix(".") else { return nil }
        return accessGroup
    }

    private func resetResult() {
        observedValue = nil
        status = "Ready"
    }

    private func run(_ action: Action) {
        guard let configuredGroup else { return }
        let service = Keychain.Service(
            id: Self.serviceID,
            accessGroup: configuredGroup,
            synchronizable: synchronizable
        )
        let account = account
        let previousValue = observedValue
        activeAction = action
        status = action == .wait ? "Waiting for a change…" : "Working…"

        operation = Task { @MainActor in
            defer {
                operation = nil
                activeAction = nil
            }
            do {
                switch action {
                case .save:
                    let value = UUID().uuidString
                    try await service.save(account: account, password: value)
                    observedValue = value
                    status = "Saved on this device"
                case .read:
                    observedValue = try await service.fetchPassword(account: account)
                    status = observedValue == nil ? "No value found" : "Value found"
                case .wait:
                    let clock = ContinuousClock()
                    let deadline = clock.now + .seconds(90)
                    while clock.now < deadline {
                        try Task.checkCancellation()
                        let value = try await service.fetchPassword(account: account)
                        if value != previousValue {
                            observedValue = value
                            status = value == nil ? "Value deleted" : "New value received"
                            return
                        }
                        try await Task.sleep(for: .seconds(2))
                    }
                    status = "No change after 90 seconds"
                case .delete:
                    try await service.delete(account: account)
                    observedValue = nil
                    status = "Deleted on this device"
                }
            } catch is CancellationError {
                status = "Stopped waiting"
            } catch let code as OSStatus {
                let message = SecCopyErrorMessageString(code, nil) as String?
                status = "Keychain error \(code)\(message.map { ": \($0)" } ?? "")"
            } catch {
                status = error.localizedDescription
            }
        }
    }

    private enum Action {
        case save, read, wait, delete
    }
}
