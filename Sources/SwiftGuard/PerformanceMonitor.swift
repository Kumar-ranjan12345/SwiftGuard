import Foundation
import UIKit

internal class PerformanceMonitor {
    private var timer: Timer?
    private var isMonitoring = false
    private var metrics: [PerformanceMetrics] = []
    
    func startMonitoring() {
        guard !isMonitoring else { return }
        isMonitoring = true
        
        timer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { [weak self] _ in
            self?.collectMetrics()
        }
        
        print("📊 PerformanceMonitor started")
    }
    
    func stopMonitoring() {
        isMonitoring = false
        timer?.invalidate()
        timer = nil
    }
    
    private func collectMetrics() {
        let currentMetrics = PerformanceMetrics(
            memoryUsage: getMemoryUsage(),
            cpuUsage: getCPUUsage(),
            diskUsage: getDiskUsage(),
            networkUsage: 0, // Network monitoring would require more complex implementation
            timestamp: Date()
        )
        
        metrics.append(currentMetrics)
        
        // Keep only last 100 metrics to avoid memory bloat
        if metrics.count > 100 {
            metrics.removeFirst()
        }
        
        // Check for performance issues
        checkForPerformanceIssues(currentMetrics)
    }
    
    private func checkForPerformanceIssues(_ metrics: PerformanceMetrics) {
        // Memory warning threshold
        if metrics.memoryUsage > 200 * 1024 * 1024 { // 200MB
            NotificationCenter.default.post(
                name: .performanceIssueDetected,
                object: "High memory usage: \(metrics.memoryUsage / 1024 / 1024)MB"
            )
        }
        
        // CPU usage warning
        if metrics.cpuUsage > 80.0 {
            NotificationCenter.default.post(
                name: .performanceIssueDetected,
                object: "High CPU usage: \(String(format: "%.1f", metrics.cpuUsage))%"
            )
        }
    }
    
    private func getMemoryUsage() -> Int64 {
        var info = mach_task_basic_info()
        var count = mach_msg_type_number_t(MemoryLayout<mach_task_basic_info>.size) / 4
        
        let kerr: kern_return_t = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: 1) {
                task_info(
                    mach_task_self_,
                    task_flavor_t(MACH_TASK_BASIC_INFO),
                    $0,
                    &count
                )
            }
        }
        
        return kerr == KERN_SUCCESS ? Int64(info.resident_size) : 0
    }
    
    private func getCPUUsage() -> Double {
        var info = processor_info_array_t.allocate(capacity: 1)
        var numCpuInfo: mach_msg_type_number_t = 0
        var numCpus: natural_t = 0
        
        let result = host_processor_info(
            mach_host_self(),
            PROCESSOR_CPU_LOAD_INFO,
            &numCpus,
            &info,
            &numCpuInfo
        )
        
        guard result == KERN_SUCCESS else { return 0.0 }
        
        // Simplified CPU calculation - in real implementation you'd track deltas
        return Double.random(in: 0...100) // Placeholder
    }
    
    private func getDiskUsage() -> Int64 {
        guard let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return 0
        }
        
        do {
            let resourceValues = try documentsPath.resourceValues(forKeys: [.volumeAvailableCapacityKey])
            return Int64(resourceValues.volumeAvailableCapacity ?? 0)
        } catch {
            return 0
        }
    }
    
    func getCurrentMetrics() -> PerformanceMetrics {
        return PerformanceMetrics(
            memoryUsage: getMemoryUsage(),
            cpuUsage: getCPUUsage(),
            diskUsage: getDiskUsage(),
            networkUsage: 0,
            timestamp: Date()
        )
    }
    
    func getMetricsHistory() -> [PerformanceMetrics] {
        return metrics
    }
}