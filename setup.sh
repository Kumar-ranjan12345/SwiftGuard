#!/bin/bash

echo "🛡️ SwiftGuard Setup Script"
echo "========================"

# Check if git is initialized
if [ ! -d ".git" ]; then
    echo "Initializing git repository..."
    git init
    git add .
    git commit -m "Initial commit: SwiftGuard framework"
else
    echo "Git repository already exists"
fi

echo ""
echo "Next steps:"
echo "1. Create a new repository on GitHub"
echo "2. Add remote: git remote add origin https://github.com/yourusername/SwiftGuard.git"
echo "3. Push code: git push -u origin main"
echo "4. Create a release tag: git tag v1.0.0 && git push origin v1.0.0"
echo ""
echo "Then in your iOS projects:"
echo "- Xcode → File → Add Package Dependencies"
echo "- Enter: https://github.com/yourusername/SwiftGuard.git"
echo ""
echo "Usage in your app:"
echo "import SwiftGuard"
echo "SwiftGuard.install() // in AppDelegate"