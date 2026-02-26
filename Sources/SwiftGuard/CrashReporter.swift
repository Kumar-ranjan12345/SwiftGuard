import Foundation
import UIKit

// C-compatible signal handler function
func handleSignalC(_ signal: Int32) {
    CrashReporter.handleSignal(signal)
}

internal class CrashReporter {
    internal var crashReports: [CrashReport] = []
    private var isMonitoring = false
    
    func startMonitoring() {
        guard !isMonitoring else { return }
        isMonitoring = true
        
        // Set up exception handler
        NSSetUncaughtExceptionHandler { exception in
            CrashReporter.handleException(exception)
        }
        
        // Set up signal handler for crashes
        signal(SIGABRT, handleSignalC)
        signal(SIGILL, handleSignalC)
        signal(SIGSEGV, handleSignalC)
        signal(SIGFPE, handleSignalC)
        signal(SIGBUS, handleSignalC)
        signal(SIGPIPE, handleSignalC)
        
        print("🛡️ CrashReporter started monitoring")
    }
    
    func stopMonitoring() {
        isMonitoring = false
        NSSetUncaughtExceptionHandler(nil)
    }
    
    static func handleException(_ exception: NSException) {
        let crashReport = CrashReport(
            crashType: "NSException: \(exception.name.rawValue)",
            timestamp: Date(),
            stackTrace: exception.callStackSymbols,
            appVersion: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown",
            deviceInfo: "\(UIDevice.current.model) - iOS \(UIDevice.current.systemVersion)"
        )
        
        MemoryProfiler.shared.crashReporter?.crashReports.append(crashReport)
        
        // Save crash report to disk for persistence
        saveCrashReport(crashReport)
        
        NotificationCenter.default.post(
            name: .crashDetected,
            object: crashReport
        )
    }
    
    static func handleSignal(_ signal: Int32) {
        let signalName = getSignalName(signal)
        
        let crashReport = CrashReport(
            crashType: "Signal: \(signalName)",
            timestamp: Date(),
            stackTrace: Thread.callStackSymbols,
            appVersion: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown",
            deviceInfo: "\(UIDevice.current.model) - iOS \(UIDevice.current.systemVersion)"
        )
        
        MemoryProfiler.shared.crashReporter?.crashReports.append(crashReport)
        
        // Save crash report to disk
        saveCrashReport(crashReport)
        
        NotificationCenter.default.post(
            name: .crashDetected,
            object: crashReport
        )
    }
    
    private static func getSignalName(_ signal: Int32) -> String {
        switch signal {
        case SIGABRT: return "SIGABRT"
        case SIGILL: return "SIGILL"
        case SIGSEGV: return "SIGSEGV"
        case SIGFPE: return "SIGFPE"
        case SIGBUS: return "SIGBUS"
        case SIGPIPE: return "SIGPIPE"
        default: return "Unknown Signal (\(signal))"
        }
    }
    
    private static func saveCrashReport(_ crashReport: CrashReport) {
        guard let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return
        }
        
        let crashesDirectory = documentsPath.appendingPathComponent("LeakCanaryCrashes")
        
        do {
            try FileManager.default.createDirectory(at: crashesDirectory, withIntermediateDirectories: true)
            
            let crashFile = crashesDirectory.appendingPathComponent("\(crashReport.id.uuidString).json")
            let crashData = try JSONEncoder().encode(crashReport)
            try crashData.write(to: crashFile)
        } catch {
            print("Failed to save crash report: \(error)")
        }
    }
    
    func getCrashReports() -> [CrashReport] {
        return crashReports + loadSavedCrashReports()
    }
    
    private func loadSavedCrashReports() -> [CrashReport] {
        guard let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return []
        }
        
        let crashesDirectory = documentsPath.appendingPathComponent("LeakCanaryCrashes")
        
        do {
            let crashFiles = try FileManager.default.contentsOfDirectory(at: crashesDirectory, includingPropertiesForKeys: nil)
            var savedCrashes: [CrashReport] = []
            
            for file in crashFiles where file.pathExtension == "json" {
                let crashData = try Data(contentsOf: file)
                let crashReport = try JSONDecoder().decode(CrashReport.self, from: crashData)
                savedCrashes.append(crashReport)
            }
            
            return savedCrashes
        } catch {
            return []
        }
    }
}

// MARK: - Make CrashReport Codable
extension CrashReport: Codable {
    enum CodingKeys: String, CodingKey {
        case crashType, timestamp, stackTrace, appVersion, deviceInfo
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        crashType = try container.decode(String.self, forKey: .crashType)
        timestamp = try container.decode(Date.self, forKey: .timestamp)
        stackTrace = try container.decode([String].self, forKey: .stackTrace)
        appVersion = try container.decode(String.self, forKey: .appVersion)
        deviceInfo = try container.decode(String.self, forKey: .deviceInfo)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(crashType, forKey: .crashType)
        try container.encode(timestamp, forKey: .timestamp)
        try container.encode(stackTrace, forKey: .stackTrace)
        try container.encode(appVersion, forKey: .appVersion)
        try container.encode(deviceInfo, forKey: .deviceInfo)
    }
}