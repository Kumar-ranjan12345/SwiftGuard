import Foundation
import UIKit

/// Main entry point for SwiftGuard - just like Android's LeakCanary
public class SwiftGuard {
    
    /// Install SwiftGuard in your app - call this in AppDelegate or SceneDelegate
    /// This will automatically start monitoring and show leaks in a debug overlay
    public static func install() {
        #if DEBUG
        MemoryProfiler.shared.start()
        setupDebugGesture()
        print("🛡️ SwiftGuard installed! Shake device or triple-tap to view leaks")
        #endif
    }
    
    /// Show the leak analysis screen manually
    public static func showLeaks() {
        #if DEBUG
        MemoryProfiler.shared.showDebugUI()
        #endif
    }
    
    /// Show prompt asking if user wants to view leaks (like LeakCanary)
    public static func showLeakPrompt() {
        #if DEBUG
        DispatchQueue.main.async {
            let leakCount = MemoryProfiler.shared.getAllLeaks().count
            
            let alert = UIAlertController(
                title: "🛡️ SwiftGuard",
                message: leakCount > 0 ? 
                    "Found \(leakCount) memory leak\(leakCount == 1 ? "" : "s"). View details?" :
                    "No memory leaks detected yet. Continue monitoring?",
                preferredStyle: .alert
            )
            
            if leakCount > 0 {
                alert.addAction(UIAlertAction(title: "View Leaks", style: .default) { _ in
                    showLeaks()
                })
            }
            
            alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
            
            if let topVC = UIApplication.shared.topViewController() {
                topVC.present(alert, animated: true)
            }
        }
        #endif
    }
    
    private static func setupDebugGesture() {
        // Add shake gesture to show debug UI
        NotificationCenter.default.addObserver(
            forName: UIDevice.orientationDidChangeNotification,
            object: nil,
            queue: .main
        ) { _ in
            // This will be triggered by shake gesture via motion events
        }
        
        // Add triple-tap gesture
        DispatchQueue.main.async {
            if let window = UIApplication.shared.windows.first {
                let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTripleTap))
                tapGesture.numberOfTapsRequired = 3
                window.addGestureRecognizer(tapGesture)
            }
        }
    }
    
    @objc private static func handleTripleTap() {
        showLeakPrompt()
    }
}

// MARK: - UIApplication Extension for Shake Detection
extension UIApplication {
    open override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        if motion == .motionShake {
            SwiftGuard.showLeakPrompt()
        }
    }
}