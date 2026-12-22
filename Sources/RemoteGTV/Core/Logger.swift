import Foundation
import os.log

class Logger: ObservableObject {
    static let shared = Logger()
    
    @Published var logs: [LogEntry] = []
    private let queue = DispatchQueue(label: "com.remotegtv.logger", qos: .utility)
    
    struct LogEntry: Identifiable {
        let id = UUID()
        let date: Date
        let category: String
        let message: String
        let type: OSLogType
    }
    
    static let timeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss.SSS"
        return f
    }()
    
    private let maxLogEntries = 250
    
    // System log
    private let systemLog = OSLog(subsystem: "com.geosub.RemoteGTV", category: "Network")
    
    func log(_ message: String, category: String = "General", type: OSLogType = .default) {
        // 1. Log to System Console (Unified Logging)
        os_log("%{public}@", log: systemLog, type: type, "[\(category)] \(message)")
        
        // 2. Keep in memory for UI/Export
        queue.async {
            let entry = LogEntry(date: Date(), category: category, message: message, type: type)
            DispatchQueue.main.async {
                self.logs.append(entry)
                if self.logs.count > self.maxLogEntries {
                    self.logs.removeFirst(self.logs.count - self.maxLogEntries)
                }
            }
        }
    }
    
    func exportLogs() -> String {
        return logs.map { entry in
            let time = Self.timeFormatter.string(from: entry.date)
            return "[\(time)] [\(entry.category)] \(entry.message)"
        }.joined(separator: "\n")
    }
    
    func clear() {
        queue.async {
            DispatchQueue.main.async {
                self.logs.removeAll()
            }
        }
    }
}
