import Foundation
import WebKit
import Network
import Combine

@MainActor
class WebViewModel: ObservableObject {
    @Published var estimatedProgress: Double = 0.0
    @Published var isOffline: Bool = false

    var webView: WKWebView?
    private let monitor = NWPathMonitor()
    private let monitorQueue = DispatchQueue(label: "NetworkMonitor")

    static let gameURL = URL(string: "https://openfront.io")!

    init() {
        startNetworkMonitoring()
    }

    private func startNetworkMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            Task { @MainActor in
                let wasOffline = self?.isOffline ?? false
                self?.isOffline = path.status != .satisfied
                if wasOffline && path.status == .satisfied {
                    self?.retry()
                }
            }
        }
        monitor.start(queue: monitorQueue)
    }

    func retry() {
        isOffline = false
        webView?.load(URLRequest(url: Self.gameURL))
    }

    func reload() {
        webView?.reload()
    }

    func clearCache() {
        let dataStore = WKWebsiteDataStore.default()
        let types = WKWebsiteDataStore.allWebsiteDataTypes()
        dataStore.fetchDataRecords(ofTypes: types) { records in
            dataStore.removeData(ofTypes: types, for: records) {
                Task { @MainActor in
                    self.retry()
                }
            }
        }
    }
}
