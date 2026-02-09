# FocusForge

A beautiful, offline-first SwiftUI habit tracker and focus timer app built with MVVM architecture.

## 🎯 Features

### Habit Management
- ✅ Create and track daily habits
- 🔥 Track daily streaks for each habit
- 📊 View completion progress
- ✏️ Edit and delete habits
- 🎨 Beautiful animations and haptic feedback

### Focus Timer
- ⏱️ 25-minute Pomodoro timer
- ▶️ Start, pause, resume, and reset controls
- 📈 Track completed sessions
- 🎉 Celebration alerts on completion
- 🎯 Visual progress indicator

### Statistics
- 📊 Total sessions and focus time
- 📅 Sessions completed today and this week
- 🔥 Longest and average habit streaks
- 📝 Recent activity timeline
- 🔄 Pull-to-refresh support

## 🏗️ Architecture

### MVVM Pattern
- **Models**: Data structures with business logic
  - `Habit.swift` - Habit model with streak calculation
  - `FocusSession.swift` - Focus session tracking
  - `StorageManager.swift` - UserDefaults persistence

- **ViewModels**: State management and business logic
  - `HabitViewModel.swift` - Habit CRUD operations
  - `FocusViewModel.swift` - Timer control and session management

- **Views**: SwiftUI user interface
  - `ContentView.swift` - Tab navigation
  - `HomeView.swift` - Habit list and management
  - `FocusView.swift` - Pomodoro timer interface
  - `StatsView.swift` - Statistics dashboard

## 💾 Data Persistence

- Uses UserDefaults for local storage
- Codable models with JSON encoding
- ISO8601 date encoding for consistency
- Automatic data synchronization
- No network requirements

## 🎨 UI/UX Features

- Clean, minimal design
- SF Symbols throughout
- Automatic Dark Mode support
- Smooth animations and transitions
- Haptic feedback
- Accessibility labels
- Pull-to-refresh
- Swipe actions
- Empty state views

## 🔧 Technical Details

- **Language**: Swift
- **Framework**: SwiftUI
- **Minimum iOS**: iOS 17.0+
- **Architecture**: MVVM
- **Storage**: UserDefaults
- **Dependencies**: None (zero third-party libraries)

## 📱 Screens

### Home (Habits)
- List of all habits
- Daily completion progress circle
- Quick completion toggle with checkmarks
- Swipe to edit or delete
- Add new habits with validation

### Focus
- Large circular timer display
- Session statistics (today/total)
- Intuitive controls
- Progress visualization
- Session completion alerts

### Stats
- Focus session metrics
- Habit completion statistics
- Recent activity timeline
- Empty states with helpful tips
- Pull-to-refresh

## 🚀 Getting Started

1. Open the project in Xcode
2. Select your target device or simulator
3. Press Cmd+R to build and run
4. Start creating habits and focus sessions!

## ✨ Key Highlights

- ✅ **100% Offline** - Works without internet
- 🎯 **Lightweight** - Under 25MB app size
- 🔒 **Privacy First** - All data stored locally
- 🎨 **Beautiful UI** - Modern SwiftUI design
- ⚡ **Fast & Responsive** - Optimized performance
- ♿ **Accessible** - VoiceOver support
- 🌙 **Dark Mode** - Automatic theme support

## 📝 Code Quality

- Comprehensive error handling
- Input validation
- Memory management (weak references)
- Sorted and unique data
- Guard statements for safety
- Clear documentation
- Consistent naming conventions
- SOLID principles

## 🔮 Future Enhancements

This is a complete, production-ready app. Possible future additions:
- Custom timer durations
- Habit categories
- Charts and visualizations
- Export data
- Widgets
- Notifications

## 📄 License

Created by EDRIK BENO on 09/02/26

---

**Built with ❤️ using SwiftUI**
