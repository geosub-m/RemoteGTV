import Foundation
import Network
import Combine

class DiscoveryManager: ObservableObject {
    @Published var discoveredDevices: [NWBrowser.Result] = []
    
    private var browser: NWBrowser?
    
    func startDiscovery() {
        stopDiscovery()
        
        let descriptor = NWBrowser.Descriptor.bonjour(type: "_androidtvremote2._tcp", domain: "local.")
        let parameters = NWParameters.tcp
        
        let newBrowser = NWBrowser(for: descriptor, using: parameters)
        newBrowser.browseResultsChangedHandler = { [weak self] results, _ in
            DispatchQueue.main.async {
                self?.discoveredDevices = Array(results)
                Logger.shared.log("Discovered \(results.count) devices", category: "Discovery")
            }
        }
        browser = newBrowser
        newBrowser.start(queue: .main)
    }
    
    func stopDiscovery() {
        browser?.cancel()
        browser = nil
    }
}
