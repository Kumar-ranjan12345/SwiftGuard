# SwiftGuard

A memory leak detection library for iOS, inspired by Android's LeakCanary. Automatically detects memory leaks, crashes, and performance issues in your iOS apps during development.

## Features

- **Automatic Memory Leak Detection** - Detects view controller and object leaks
- **Crash Reporting** - Captures and displays crash information
- **Performance Monitoring** - Tracks memory usage, CPU, and disk usage
- **Easy Integration** - Just one line of code to get started
- **Debug UI** - Beautiful interface to view all detected issues
- **Non-intrusive** - Only active in DEBUG builds

## Installation

### Swift Package Manager

Add this to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/yourusername/SwiftGuard.git", from: "1.0.0")
]
```

Or add it through Xcode:
1. File → Add Package Dependencies
2. Enter the repository URL
3. Add to your target

## Usage

### Basic Setup

Just add one line to your `AppDelegate` or `SceneDelegate`:

```swift
import SwiftGuard

// In AppDelegate.swift
func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
    SwiftGuard.install()
    return true
}

// Or in SceneDelegate.swift
func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
    SwiftGuard.install()
    // ... rest of your setup
}
```

That's it! 🎉

### How to View Leaks

SwiftGuard detects leaks silently in the background. To view detected leaks:

**Method 1: Shake Device**
- Shake your iOS device
- A prompt will appear asking if you want to view leaks
- Tap "View Leaks" to open the leak viewer

**Method 2: Triple-tap Screen**  
- Triple-tap anywhere on the screen
- Same prompt will appear

**Method 3: Programmatically**
```swift
// Show prompt first
SwiftGuard.showLeakPrompt()

// Or go directly to leak viewer
SwiftGuard.showLeaksNow()
```

**Method 4: For Testing**
```swift
// In your code, add this to test the leak viewer
SwiftGuard.showLeaksNow()
```

### What Gets Detected

- **View Controller Leaks**: VCs that should be deallocated but aren't
- **High Memory Usage**: When your app uses excessive memory
- **Crashes**: Exceptions and signals with full stack traces
- **Performance Issues**: High CPU usage and memory warnings

## Example Output

SwiftGuard runs completely silently in the background:

```
SwiftGuard installed! Shake device or triple-tap to check for leaks
LeakDetector started monitoring
CrashReporter started monitoring  
PerformanceMonitor started

// When leaks are detected (only in console):
SwiftGuard: Memory leak detected in MyViewController
```

**No interruptions to your development flow!** Shake when you want to check for leaks.

The debug UI shows:
- **Leaks tab**: All detected memory leaks with retain counts
- **Crashes tab**: Crash reports with stack traces
- **Performance tab**: Current memory and CPU usage

## How It Works

SwiftGuard uses several techniques:

1. **Method Swizzling**: Hooks into UIViewController lifecycle methods
2. **Weak References**: Tracks objects that should be deallocated
3. **Memory Monitoring**: Periodically checks memory usage patterns
4. **Exception Handling**: Captures crashes and signals
5. **Heuristic Analysis**: Identifies suspicious memory patterns

## Best Practices

- Only use in DEBUG builds (automatically handled)
- Don't rely on it for production crash reporting
- Use alongside Instruments for deeper analysis
- Fix leaks as soon as they're detected

## Requirements

- iOS 13.0+
- Swift 5.9+
- Xcode 15.0+

## Contributing

1. Fork the repository
2. Create your feature branch
3. Add tests for new functionality
4. Submit a pull request

## License

MIT License - see LICENSE file for details.

## Inspiration

This project is inspired by Square's [LeakCanary](https://github.com/square/leakcanary) for Android. We wanted to bring the same ease of use and automatic leak detection to iOS development.