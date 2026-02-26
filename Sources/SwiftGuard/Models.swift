import Foundation
import UIKit

// MARK: - Memory Leak Model
public struct MemoryLeak {
    public let id = UUID()
    public let className: String
    public let retainCount: CFIndex
    public let timestamp: Date
    public let stackTrace: [String]
    public let memorySize: Int64
    public let description: String
    
    public init(
        className: String,
        retainCount: CFIndex,
        timestamp: Date = Date(),
        stackTrace: [String] = Thread.callStackSymbols,
        memorySize: Int64 = 0
    ) {
        self.className = className
        self.retainCount = retainCount
        self.timestamp = timestamp
        self.stackTrace = stackTrace
        self.memorySize = memorySize
        self.description = "Memory leak detected in \(className) with retain count: \(retainCount)"
    }
}

// MARK: - Crash Report Model
public struct CrashReport {
    public let id = UUID()
    public let crashType: String
    public let timestamp: Date
    public let stackTrace: [String]
    public let appVersion: String
    public let deviceInfo: String
    
    public init(
        crashType: String,
        timestamp: Date = Date(),
        stackTrace: [String] = Thread.callStackSymbols,
        appVersion: String = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown",
        deviceInfo: String? = nil
    ) {
        self.crashType = crashType
        self.timestamp = timestamp
        self.stackTrace = stackTrace
        self.appVersion = appVersion
        self.deviceInfo = deviceInfo ?? UIDevice.current.model
    }
}

// MARK: - Performance Metrics Model
public struct PerformanceMetrics {
    public let memoryUsage: Int64
    public let cpuUsage: Double
    public let diskUsage: Int64
    public let networkUsage: Int64
    public let timestamp: Date
    
    public init(
        memoryUsage: Int64 = 0,
        cpuUsage: Double = 0.0,
        diskUsage: Int64 = 0,
        networkUsage: Int64 = 0,
        timestamp: Date = Date()
    ) {
        self.memoryUsage = memoryUsage
        self.cpuUsage = cpuUsage
        self.diskUsage = diskUsage
        self.networkUsage = networkUsage
        self.timestamp = timestamp
    }
}

// MARK: - File Analysis Model
public struct FileAnalysis {
    public let fileName: String
    public let fileSize: Int64
    public let isDeadCode: Bool
    public let lastAccessed: Date
    public let dependencies: [String]
    
    public init(
        fileName: String,
        fileSize: Int64,
        isDeadCode: Bool = false,
        lastAccessed: Date = Date(),
        dependencies: [String] = []
    ) {
        self.fileName = fileName
        self.fileSize = fileSize
        self.isDeadCode = isDeadCode
        self.lastAccessed = lastAccessed
        self.dependencies = dependencies
    }
}

// MARK: - Notification Names
extension Notification.Name {
    static let memoryLeakDetected = Notification.Name("memoryLeakDetected")
    static let crashDetected = Notification.Name("crashDetected")
    static let performanceIssueDetected = Notification.Name("performanceIssueDetected")
}