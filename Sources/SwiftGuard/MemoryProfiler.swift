import Foundation
import UIKit

internal class MemoryProfiler {
    static let shared = MemoryProfiler()
    
    internal var leakDetector: LeakDetector?
    internal var crashReporter: CrashReporter?
    private var performanceMonitor: PerformanceMonitor?
    private var isRunning = false
    
    private init() {}
    
    func start() {
        guard !isRunning else { return }
        isRunning = true
        
        leakDetector = LeakDetector()
        crashReporter = CrashReporter()
        performanceMonitor = PerformanceMonitor()
        
        leakDetector?.startMonitoring()
        crashReporter?.startMonitoring()
        performanceMonitor?.startMonitoring()
        
        // Listen for leak notifications
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleLeakDetected),
            name: .memoryLeakDetected,
            object: nil
        )
    }
    
    func stop() {
        isRunning = false
        leakDetector?.stopMonitoring()
        crashReporter?.stopMonitoring()
        performanceMonitor?.stopMonitoring()
        NotificationCenter.default.removeObserver(self)
    }
    
    @objc private func handleLeakDetected(_ notification: Notification) {
        guard let leak = notification.object as? MemoryLeak else { return }
        
        DispatchQueue.main.async {
            self.showLeakNotification(leak)
        }
    }
    
    private func showLeakNotification(_ leak: MemoryLeak) {
        // Show a subtle notification that a leak was detected
        let alert = UIAlertController(
            title: "🐶 Memory Leak Detected",
            message: "Leak in \(leak.className). Tap to view details.",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "View", style: .default) { _ in
            self.showDebugUI()
        })
        
        alert.addAction(UIAlertAction(title: "Dismiss", style: .cancel))
        
        if let topVC = UIApplication.shared.topViewController() {
            topVC.present(alert, animated: true)
        }
    }
    
    func showDebugUI() {
        let debugVC = LeakCanaryViewController()
        let navController = UINavigationController(rootViewController: debugVC)
        
        if let topVC = UIApplication.shared.topViewController() {
            topVC.present(navController, animated: true)
        }
    }
    
    func getAllLeaks() -> [MemoryLeak] {
        return leakDetector?.getDetectedLeaks() ?? []
    }
    
    func getAllCrashes() -> [CrashReport] {
        return crashReporter?.getCrashReports() ?? []
    }
    
    func getPerformanceMetrics() -> PerformanceMetrics {
        return performanceMonitor?.getCurrentMetrics() ?? PerformanceMetrics()
    }
}

// MARK: - UIApplication Extension
extension UIApplication {
    func topViewController() -> UIViewController? {
        guard let windowScene = connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first(where: { $0.isKeyWindow }) else {
            return nil
        }
        
        return window.rootViewController?.topMostViewController()
    }
}

extension UIViewController {
    func topMostViewController() -> UIViewController {
        if let presentedViewController = presentedViewController {
            return presentedViewController.topMostViewController()
        }
        
        if let navigationController = self as? UINavigationController {
            return navigationController.visibleViewController?.topMostViewController() ?? self
        }
        
        if let tabBarController = self as? UITabBarController {
            return tabBarController.selectedViewController?.topMostViewController() ?? self
        }
        
        return self
    }
}