# SwiftGuard

A memory leak detection library for iOS, inspired by Android's LeakCanary. Automatically detects memory leaks, crashes, and performance issues in your iOS apps during development.

## How It Works

SwiftGuard works exactly like LeakCanary:

1. **Install once** - Add `SwiftGuard.install()` in your AppDelegate
2. **Use your app normally** - Navigate through screens, open/close views
3. **Shake to check leaks** - Shows all leaks detected since app launch
4. **More screens = more data** - Leaks accumulate as you navigate
5. **Restart app = fresh start** - Leak history clears on app restart

## Installation

### Swift Package Manager

Add this to your project:

1. Xcode → File → Add Package Dependencies
2. Enter: `https://github.com/Kumar-ranjan12345/SwiftGuard.git`
3. Add to your target

## Usage

### One Line Setup

```swift
import SwiftGuard

// In AppDelegate.swift
func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
    SwiftGuard.install()
    return true
}
```

That's it! SwiftGuard now monitors your entire app.

### How to View Leaks

**Shake Device** - Shows all leaks detected since app launch
- Navigate through your app (home → profile → settings → etc.)
- Shake device at any point
- View accumulated leaks from your navigation journey

**For Testing**
```swift
// Add anywhere to test the leak viewer immediately
SwiftGuard.showLeaksNow()
```

## Example Workflow

```
1. Launch app → SwiftGuard starts monitoring
2. Navigate: Home → Profile → Settings → Detail View
3. Shake device → "Found 2 memory leaks. View details?"
4. Tap "View Leaks" → See leak details for Profile and Settings screens
5. Continue using app → More leaks may accumulate
6. Shake again → See all leaks since app launch
7. Restart app → Fresh start, leak history cleared
```

## What Gets Detected

- **View Controller Leaks** - VCs that should be deallocated but aren't
- **High Memory Usage** - When your app uses excessive memory  
- **Crashes** - Exceptions and signals with full stack traces
- **Performance Issues** - High CPU usage and memory warnings

## Console Output

SwiftGuard runs silently with minimal console output:

```
SwiftGuard installed! Shake device or triple-tap to view leaks
LeakDetector started monitoring
CrashReporter started monitoring  
PerformanceMonitor started

// When leaks are detected:
SwiftGuard: Memory leak detected in ProfileViewController
SwiftGuard: Memory leak detected in SettingsViewController
```

## Features

- **Silent Background Monitoring** - No interruptions to your development
- **Cumulative Leak Detection** - Tracks leaks across your entire app session
- **Clean UI** - Professional leak viewer with detailed information
- **Crash Reporting** - Captures and displays crash information  
- **Performance Monitoring** - Tracks memory usage and performance
- **DEBUG Only** - Automatically disabled in release builds

## Requirements

- iOS 13.0+
- Swift 5.9+
- Xcode 15.0+
- DEBUG builds only (automatically disabled in release)

## Best Practices

- Install in AppDelegate for full app coverage
- Shake periodically during development to check for leaks
- Fix leaks as soon as they're detected
- Use alongside Instruments for deeper analysis
- Test different navigation flows to catch various leak scenarios

## Contributing

1. Fork the repository
2. Create your feature branch
3. Add tests for new functionality  
4. Submit a pull request

## License

MIT License - see LICENSE file for details.

## Inspiration

This project is inspired by Square's [LeakCanary](https://github.com/square/leakcanary) for Android. We wanted to bring the same ease of use and automatic leak detection to iOS development.