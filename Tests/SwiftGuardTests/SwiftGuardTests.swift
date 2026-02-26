import XCTest
@testable import SwiftGuard

final class SwiftGuardTests: XCTestCase {
    
    override func setUp() {
        super.setUp()
        // Reset state before each test
        MemoryProfiler.shared.stop()
    }
    
    func testMemoryLeakModel() {
        let leak = MemoryLeak(
            className: "TestViewController",
            retainCount: 2,
            timestamp: Date(),
            stackTrace: ["frame1", "frame2"],
            memorySize: 1024
        )
        
        XCTAssertEqual(leak.className, "TestViewController")
        XCTAssertEqual(leak.retainCount, 2)
        XCTAssertEqual(leak.memorySize, 1024)
        XCTAssertEqual(leak.stackTrace.count, 2)
        XCTAssertTrue(leak.description.contains("TestViewController"))
    }
    
    func testCrashReportModel() {
        let crash = CrashReport(
            crashType: "SIGABRT",
            timestamp: Date(),
            stackTrace: ["frame1", "frame2"],
            appVersion: "1.0.0",
            deviceInfo: "iPhone"
        )
        
        XCTAssertEqual(crash.crashType, "SIGABRT")
        XCTAssertEqual(crash.appVersion, "1.0.0")
        XCTAssertEqual(crash.deviceInfo, "iPhone")
        XCTAssertEqual(crash.stackTrace.count, 2)
    }
    
    func testPerformanceMetricsModel() {
        let metrics = PerformanceMetrics(
            memoryUsage: 1024 * 1024,
            cpuUsage: 50.0,
            diskUsage: 2048,
            networkUsage: 512,
            timestamp: Date()
        )
        
        XCTAssertEqual(metrics.memoryUsage, 1024 * 1024)
        XCTAssertEqual(metrics.cpuUsage, 50.0)
        XCTAssertEqual(metrics.diskUsage, 2048)
        XCTAssertEqual(metrics.networkUsage, 512)
    }
    
    func testLeakDetectorInitialization() {
        let detector = LeakDetector()
        XCTAssertNotNil(detector)
        
        // Test that we can start and stop monitoring
        detector.startMonitoring()
        detector.stopMonitoring()
    }
    
    func testCrashReporterInitialization() {
        let reporter = CrashReporter()
        XCTAssertNotNil(reporter)
        
        // Test that we can start and stop monitoring
        reporter.startMonitoring()
        reporter.stopMonitoring()
    }
    
    func testPerformanceMonitorInitialization() {
        let monitor = PerformanceMonitor()
        XCTAssertNotNil(monitor)
        
        // Test that we can start and stop monitoring
        monitor.startMonitoring()
        monitor.stopMonitoring()
    }
    
    func testMemoryProfilerSingleton() {
        let profiler1 = MemoryProfiler.shared
        let profiler2 = MemoryProfiler.shared
        
        XCTAssertTrue(profiler1 === profiler2, "MemoryProfiler should be a singleton")
    }
    
    func testNotificationNames() {
        XCTAssertEqual(Notification.Name.memoryLeakDetected.rawValue, "memoryLeakDetected")
        XCTAssertEqual(Notification.Name.crashDetected.rawValue, "crashDetected")
        XCTAssertEqual(Notification.Name.performanceIssueDetected.rawValue, "performanceIssueDetected")
    }
}