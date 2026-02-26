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
        
        // Just log it silently like LeakCanary - no blocking alerts!
        print("🛡️ SwiftGuard: Memory leak detected in \(leak.className)")
        
        // Optional: Show a very brief, non-blocking toast-style notification
        // Only show if this is a new unique leak
        if !hasShownNotificationFor(leak.className) {
            showSubtleNotification(leak)
        }
    }
    
    private var shownNotifications: Set<String> = []
    
    private func hasShownNotificationFor(_ className: String) -> Bool {
        if shownNotifications.contains(className) {
            return true
        }
        shownNotifications.insert(className)
        return false
    }
    
    private func showSubtleNotification(_ leak: MemoryLeak) {
        // Show a very brief, non-intrusive notification
        DispatchQueue.main.async {
            if let window = UIApplication.shared.windows.first {
                let toastView = self.createToastView(for: leak)
                window.addSubview(toastView)
                
                // Auto-dismiss after 3 seconds
                UIView.animate(withDuration: 0.3, animations: {
                    toastView.alpha = 1.0
                }) { _ in
                    UIView.animate(withDuration: 0.3, delay: 2.5, animations: {
                        toastView.alpha = 0.0
                    }) { _ in
                        toastView.removeFromSuperview()
                    }
                }
            }
        }
    }
    
    private func createToastView(for leak: MemoryLeak) -> UIView {
        let toastView = UIView()
        toastView.backgroundColor = UIColor.systemRed.withAlphaComponent(0.9)
        toastView.layer.cornerRadius = 8
        toastView.alpha = 0.0
        
        let label = UILabel()
        label.text = "🛡️ Leak detected: \(leak.className)"
        label.textColor = .white
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.translatesAutoresizingMaskIntoConstraints = false
        
        toastView.addSubview(label)
        
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: toastView.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: toastView.centerYAnchor),
            toastView.widthAnchor.constraint(equalTo: label.widthAnchor, constant: 20),
            toastView.heightAnchor.constraint(equalToConstant: 40)
        ])
        
        // Position at top of screen
        toastView.translatesAutoresizingMaskIntoConstraints = false
        if let window = UIApplication.shared.windows.first {
            NSLayoutConstraint.activate([
                toastView.centerXAnchor.constraint(equalTo: window.centerXAnchor),
                toastView.topAnchor.constraint(equalTo: window.safeAreaLayoutGuide.topAnchor, constant: 10)
            ])
        }
        
        return toastView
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