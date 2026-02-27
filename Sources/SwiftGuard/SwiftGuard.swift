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
            print("🛡️ SwiftGuard: Testing UI...")
            let alert = UIAlertController(
                title: "SwiftGuard Test",
                message: "UI is working! Shake detection should work too.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            
            if let topVC = UIApplication.shared.topViewController() {
                topVC.present(alert, animated: true)
                print("🛡️ SwiftGuard: Alert presented successfully")
            } else {
                print("🛡️ SwiftGuard: Could not find top view controller")
            }
        }
        #endif
    }
    
    /// Force show leak prompt for testing
    public static func testShake() {
        #if DEBUG
        print("🛡️ SwiftGuard: Manual shake test triggered")
        showLeakPrompt()
        #endif
    }
    
    /// Show prompt asking if user wants to view leaks (like LeakCanary)
    public static func showLeakPrompt() {
        #if DEBUG
        print("🛡️ SwiftGuard: showLeakPrompt called")
        DispatchQueue.main.async {
            let leakCount = MemoryProfiler.shared.getAllLeaks().count
            print("🛡️ SwiftGuard: Found \(leakCount) leaks")
            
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
                print("🛡️ SwiftGuard: Presenting alert on \(String(describing: type(of: topVC)))")
                topVC.present(alert, animated: true)
            } else {
                print("🛡️ SwiftGuard: ERROR - Could not find top view controller to present alert")
            }
        }
        #endif
    }
    
    private static func setupDebugGesture() {
        // Simple and reliable shake detection
        DispatchQueue.main.async {
            // Add a transparent overlay window that can detect shake
            let overlayWindow = UIWindow(frame: UIScreen.main.bounds)
            overlayWindow.windowLevel = UIWindow.Level.statusBar + 1
            overlayWindow.backgroundColor = UIColor.clear
            overlayWindow.isHidden = false
            overlayWindow.rootViewController = ShakeDetectionViewController()
            
            // Store reference to prevent deallocation
            shakeWindow = overlayWindow
            
            // Add triple-tap gesture to main window
            if let mainWindow = UIApplication.shared.windows.first(where: { $0.isKeyWindow }) {
                let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTripleTap))
                tapGesture.numberOfTapsRequired = 3
                mainWindow.addGestureRecognizer(tapGesture)
            }
        }
    }
    
    private static var shakeWindow: UIWindow?
    
    @objc private static func handleTripleTap() {
        showLeakPrompt()
    }
}

// MARK: - Shake Detection View Controller
internal class ShakeDetectionViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.clear
        view.isUserInteractionEnabled = false
    }
    
    override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        super.motionEnded(motion, with: event)
        
        if motion == .motionShake {
            print("🛡️ SwiftGuard: Shake detected!")
            SwiftGuard.showLeakPrompt()
        }
    }
    
    override var canBecomeFirstResponder: Bool {
        return true
    }
}