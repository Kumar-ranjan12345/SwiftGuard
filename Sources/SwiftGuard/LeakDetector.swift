import Foundation
import UIKit
import ObjectiveC

internal class LeakDetector {
    internal var trackedViewControllers: NSHashTable<UIViewController> = NSHashTable.weakObjects()
    private var timer: Timer?
    internal var detectedLeaks: [MemoryLeak] = []
    private var isMonitoring = false
    internal var reportedLeaks: Set<String> = [] // Track already reported leaks
    
    func startMonitoring() {
        guard !isMonitoring else { return }
        isMonitoring = true
        
        // Start periodic memory checks (less frequent)
        timer = Timer.scheduledTimer(withTimeInterval: 10.0, repeats: true) { [weak self] _ in
            self?.performLeakCheck()
        }
        
        // Swizzle UIViewController methods to track lifecycle
        swizzleViewControllerMethods()
        
        print("🛡️ LeakDetector started monitoring")
    }
    
    func stopMonitoring() {
        isMonitoring = false
        timer?.invalidate()
        timer = nil
    }
    
    private func performLeakCheck() {
        checkViewControllerLeaks()
        checkMemoryGrowth()
    }
    
    private func checkViewControllerLeaks() {
        // Check for view controllers that should have been deallocated
        let allObjects = trackedViewControllers.allObjects
        
        for vc in allObjects {
            let className = String(describing: type(of: vc))
            let leakId = "\(className)_\(ObjectIdentifier(vc))"
            
            // Skip if already reported
            if reportedLeaks.contains(leakId) {
                continue
            }
            
            if vc.parent == nil && vc.presentingViewController == nil && vc.view.superview == nil {
                // This VC might be leaked - it's not in the hierarchy but still alive
                let leak = MemoryLeak(
                    className: className,
                    retainCount: CFGetRetainCount(vc),
                    timestamp: Date(),
                    stackTrace: Thread.callStackSymbols,
                    memorySize: getObjectSize(vc)
                )
                
                detectedLeaks.append(leak)
                reportedLeaks.insert(leakId) // Mark as reported
                
                NotificationCenter.default.post(
                    name: .memoryLeakDetected,
                    object: leak
                )
            }
        }
    }
    
    private func checkMemoryGrowth() {
        let currentMemory = getMemoryUsage()
        
        // Simple heuristic: if memory usage is very high, look for potential leaks
        if currentMemory > 150 * 1024 * 1024 { // 150MB threshold
            detectHighMemoryObjects()
        }
    }
    
    private func detectHighMemoryObjects() {
        // This is a simplified approach - in a real implementation,
        // you'd use more sophisticated techniques like heap snapshots
        
        let leak = MemoryLeak(
            className: "HighMemoryUsage",
            retainCount: 0,
            timestamp: Date(),
            stackTrace: Thread.callStackSymbols,
            memorySize: getMemoryUsage()
        )
        
        detectedLeaks.append(leak)
        
        NotificationCenter.default.post(
            name: .memoryLeakDetected,
            object: leak
        )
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
    
    private func getObjectSize(_ object: AnyObject) -> Int64 {
        return Int64(malloc_size(Unmanaged.passUnretained(object).toOpaque()))
    }
    
    func getDetectedLeaks() -> [MemoryLeak] {
        return detectedLeaks
    }
}

// MARK: - Method Swizzling
extension LeakDetector {
    private func swizzleViewControllerMethods() {
        swizzleMethod(
            class: UIViewController.self,
            originalSelector: #selector(UIViewController.viewDidLoad),
            swizzledSelector: #selector(UIViewController.leakCanary_viewDidLoad)
        )
        
        swizzleMethod(
            class: UIViewController.self,
            originalSelector: #selector(UIViewController.viewDidDisappear(_:)),
            swizzledSelector: #selector(UIViewController.leakCanary_viewDidDisappear(_:))
        )
    }
    
    private func swizzleMethod(class: AnyClass, originalSelector: Selector, swizzledSelector: Selector) {
        guard let originalMethod = class_getInstanceMethod(`class`, originalSelector),
              let swizzledMethod = class_getInstanceMethod(`class`, swizzledSelector) else {
            return
        }
        
        let didAddMethod = class_addMethod(
            `class`,
            originalSelector,
            method_getImplementation(swizzledMethod),
            method_getTypeEncoding(swizzledMethod)
        )
        
        if didAddMethod {
            class_replaceMethod(
                `class`,
                swizzledSelector,
                method_getImplementation(originalMethod),
                method_getTypeEncoding(originalMethod)
            )
        } else {
            method_exchangeImplementations(originalMethod, swizzledMethod)
        }
    }
}

// MARK: - UIViewController Swizzled Methods
extension UIViewController {
    @objc func leakCanary_viewDidLoad() {
        leakCanary_viewDidLoad() // Call original
        
        // Track this view controller
        MemoryProfiler.shared.leakDetector?.trackedViewControllers.add(self)
    }
    
    @objc func leakCanary_viewDidDisappear(_ animated: Bool) {
        leakCanary_viewDidDisappear(animated) // Call original
        
        // Schedule a check to see if this VC gets deallocated
        let className = String(describing: type(of: self))
        let leakId = "\(className)_\(ObjectIdentifier(self))"
        weak var weakSelf = self
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
            if let strongSelf = weakSelf {
                // Check if already reported
                if MemoryProfiler.shared.leakDetector?.reportedLeaks.contains(leakId) == true {
                    return
                }
                
                // Still alive after 5 seconds - potential leak
                let leak = MemoryLeak(
                    className: className,
                    retainCount: CFGetRetainCount(strongSelf),
                    timestamp: Date(),
                    stackTrace: Thread.callStackSymbols,
                    memorySize: Int64(malloc_size(Unmanaged.passUnretained(strongSelf).toOpaque()))
                )
                
                MemoryProfiler.shared.leakDetector?.detectedLeaks.append(leak)
                MemoryProfiler.shared.leakDetector?.reportedLeaks.insert(leakId)
                
                NotificationCenter.default.post(
                    name: .memoryLeakDetected,
                    object: leak
                )
            }
        }
    }
}