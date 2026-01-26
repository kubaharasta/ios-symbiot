import SwiftUI

@main
struct SymbiotApp: App {
    // Sledování fáze aplikace (active, inactive, background)
    @Environment(\.scenePhase) private var scenePhase

    // jedna stabilní instance pro Environment
    @State private var symbiotViewModel: SymbiotViewModel

    // drž si dependency jako uložené konstanty (bez @Injected v App)
    private let dataManager: DataManaging
    #if os(iOS)
    private let notificationManager: NotificationManaging
    #endif
    
    init() {
        _ = DIContainer.shared

        // resolve do lokálů (nepoužívá self)
        let dm: DataManaging = DIContainer.shared.resolve()
        self.dataManager = dm

        #if os(iOS)
        let nm: NotificationManaging = DIContainer.shared.resolve()
        self.notificationManager = nm
        #endif

        // init @State přes wrapper
        _symbiotViewModel = State(initialValue: SymbiotViewModel(dataManager: dm))
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
                .environment(symbiotViewModel)
                #if os(iOS)
                .environmentObject(ObservableColors.shared)
                #endif
                .task {
                    // side-effecty až po startu UI
                    ensureSymbiotExists(dataManager: dataManager)

                    #if os(iOS)
                    await requestNotificationPermissions(notificationManager: notificationManager)
                    #endif
        }
    }
        .onChange(of: scenePhase) { oldPhase, newPhase in
            if newPhase == .background || newPhase == .inactive {
                symbiotViewModel.stopHeartbeat()
                symbiotViewModel.saveToDatabase()
                print("Aplikace jde do pozadí, stav Symbiota uložen.")
                
                #if os(iOS)
                // Update app icon when app goes to background (avoids system notification during use)
                // Ensure we get the latest symbiot data and scheme
                if let symbiot = dataManager.fetchSymbiot() {
                    let happiness = symbiot.state?.currentHappiness ?? 50.0
                    let natureScore = EnvironmentScanner.shared.natureScore
                    let currentScheme = ColorSchemeManager.shared.currentScheme
                    
                    print("App going to background - Updating icon with scheme: \(currentScheme), happiness: \(happiness), natureScore: \(natureScore)")
                    
                    ColorSchemeManager.shared.updateApplicationIcon(
                        happiness: happiness,
                        natureScore: natureScore
                    )
                }
                #endif
            }
            
            if newPhase == .active {
                symbiotViewModel.startHeartbeat()
            }
        }
    }

    private func ensureSymbiotExists(dataManager: DataManaging) {
        if let symbiot = dataManager.fetchSymbiot() {
            ColorSchemeManager.shared.updateSymbiotColor(
                symbiot: symbiot,
                dataManager: dataManager,
                animated: false
            )
        } else {
            _ = dataManager.createSymbiot(name: nil)
            print("Created initial Symbiot")
        }
    }

    #if os(iOS)
    private func requestNotificationPermissions(notificationManager: NotificationManaging) async {
        _ = await notificationManager.requestAuthorization()
    }
    #endif
}
