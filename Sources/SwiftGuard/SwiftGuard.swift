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
        print("SwiftGuard installed! Shake device or triple-tap to view leaks")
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
            MemoryProfiler.shared.showDebugUI()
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
        // Set up shake detection
        ShakeDetector.shared.onShake = {
            showLeakPrompt()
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

// MARK: - Shake Detector
internal class ShakeDetector {
    static let shared = ShakeDetector()
    var onShake: (() -> Void)?
    
    private init() {
        // Swizzle the motionEnded method
        swizzleMotionEnded()
    }
    
    private func swizzleMotionEnded() {
        let originalSelector = #selector(UIWindow.motionEnded(_:with:))
        let swizzledSelector = #selector(UIWindow.swiftGuard_motionEnded(_:with:))
        
        guard let originalMethod = class_getInstanceMethod(UIWindow.self, originalSelector),
              let swizzledMethod = class_getInstanceMethod(UIWindow.self, swizzledSelector) else {
            return
        }
        
        method_exchangeImplementations(originalMethod, swizzledMethod)
    }
}

extension UIWindow {
    @objc func swiftGuard_motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        swiftGuard_motionEnded(motion, with: event) // Call original
        
        if motion == .motionShake {
            ShakeDetector.shared.onShake?()
        }
    }
}