import Foundation
import UIKit
import ObjectiveC

/// Main entry point for SwiftGuard - just like Android's LeakCanary
public class SwiftGuard {
    
    /// Install SwiftGuard in your app - call this in AppDelegate or SceneDelegate
    /// This will automatically start monitoring and show leaks in a debug overlay
    public static func install() {
        #if DEBUG
        MemoryProfiler.shared.start()
        setupDebugGesture()
        print("🛡️ SwiftGuard installed! Shake device or triple-tap to view leaks")
        
        // Add a test method - remove this in production
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            print("🛡️ SwiftGuard: To test leak viewer, call SwiftGuard.showLeaksNow() anywhere in your code")
        }
        #endif
    }
    
    /// Show the leak analysis screen manually
    public static func showLeaks() {
        #if DEBUG
        MemoryProfiler.shared.showDebugUI()
        #endif
    }
    
    /// Show leaks immediately (for testing)
    public static func showLeaksNow() {
        #if DEBUG
        DispatchQueue.main.async {
            print("🛡️ SwiftGuard: Opening leak viewer...")
            MemoryProfiler.shared.showDebugUI()
        }
        #endif
    }
    
    /// Test method - shows a simple alert to verify UI works
    public static func testUI() {
        #if DEBUG
        DispatchQueue.main.async {
            let alert = UIAlertController(
                title: "SwiftGuard Test",
                message: "UI is working! Shake detection should work too.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            
            if let topVC = UIApplication.shared.topViewController() {
                topVC.present(alert, animated: true)
            }
        }
        #endif
    }
    
    /// Show prompt asking if user wants to view leaks (like LeakCanary)
    public static func showLeakPrompt() {
        #if DEBUG
        DispatchQueue.main.async {
            let leakCount = MemoryProfiler.shared.getAllLeaks().count
            
            let alert = UIAlertController(
                title: "SwiftGuard",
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
        // Set up shake detection with a simpler approach
        DispatchQueue.main.async {
            // Create a custom window to detect shake
            let shakeWindow = ShakeDetectionWindow()
            shakeWindow.isHidden = false
            shakeWindow.windowLevel = UIWindow.Level.alert + 1
            shakeWindow.backgroundColor = UIColor.clear
            shakeWindow.isUserInteractionEnabled = false
            
            // Add triple-tap gesture to main window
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

// MARK: - Shake Detection Window
internal class ShakeDetectionWindow: UIWindow {
    override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        super.motionEnded(motion, with: event)
        
        if motion == .motionShake {
            SwiftGuard.showLeakPrompt()
        }
    }
}