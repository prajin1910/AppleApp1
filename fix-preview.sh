#!/bin/bash

# FocusForge - Fix Xcode Preview Issues
# Run this script if SwiftUI previews are not working

echo "🧹 Cleaning Xcode caches and derived data..."

# Kill Xcode and related processes
killall Xcode 2>/dev/null
killall com.apple.CoreSimulator.CoreSimulatorService 2>/dev/null

# Clean derived data
echo "📂 Removing derived data..."
rm -rf ~/Library/Developer/Xcode/DerivedData/FocusForge-*

# Clean module cache
echo "🗑️ Cleaning module cache..."
rm -rf ~/Library/Developer/Xcode/DerivedData/ModuleCache.noindex

# Clean preview cache
echo "🎨 Cleaning preview cache..."
rm -rf ~/Library/Developer/Xcode/UserData/Previews

echo ""
echo "✅ Done! Now:"
echo "   1. Open FocusForge.xcodeproj in Xcode"
echo "   2. Wait for indexing to complete"
echo "   3. Open any View file (HomeView.swift)"
echo "   4. Press Cmd + Option + P to start preview"
echo ""
