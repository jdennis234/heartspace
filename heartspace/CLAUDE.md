# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Heartspace is an iOS app built with SwiftUI that helps users recover from breakups. The app features a no-contact timer, journaling, AI chat support, progress tracking, and various emotional support tools.

## Build & Development Commands

**Build the project:**
```bash
cd /Users/jacob/Desktop/heartspace
xcodebuild -scheme heartspace -configuration Debug build
```

**Run tests:**
```bash
xcodebuild test -scheme heartspace -destination 'platform=iOS Simulator,name=iPhone 15'
```

**Clean build:**
```bash
xcodebuild clean -scheme heartspace
```

**Open in Xcode:**
```bash
open Heartspace.xcodeproj
```

## Tech Stack

- **SwiftUI** - UI framework (fallback to UIKit only if absolutely necessary)
- **Swift** - Primary language
- **CoreData** - Local persistence
- **Supabase** - Database (planned)
- **RevenueCat** - Monetization (planned)
- **TelemetryDeck** - Analytics (planned)
- **iOS only** - No cross-platform support

## Architecture Overview

### State Management Pattern
The app uses a **singleton DataManager** (`DataManager.shared`) as the central source of truth:
- `DataManager.swift:13` - Singleton instance with @Published properties
- Injected into view hierarchy via `.environmentObject()` in `heartspaceApp.swift:19`
- Manages all CoreData operations and publishes state changes to views

### View Hierarchy
```
HeartspaceApp (heartspaceApp.swift:11)
└── ContentView (ContentView.swift:63)
    └── HomeView (ContentView.swift:231)
        ├── NoContactCounterView (ContentView.swift:638)
        ├── BottomNavigationView (ContentView.swift:1010)
        ├── ProgressView (ProgressView.swift)
        ├── CommunityView (ContentView.swift:1289)
        └── ResourcesView (ResourcesView.swift)
```

### CoreData Model
All entities defined in `heartspace.xcdatamodeld/heartspace.xcdatamodel/contents`:

- **Profile** - User nickname, breakup date
- **NoContact** - Streak tracking (start date, current streak days, total resets)
- **JournalEntry** - User journal entries with content, dates, tags
- **Milestone** - Achievement badges (7, 14, 30, 60, 90, 180, 365 days)
- **DailyPledge** - Daily affirmations with completion status
- **AppSettings** - Notification preferences, reminder times
- **KickListItem** - Goals/tasks list
- **ChatMessage** - AI chat conversation history

### Navigation Pattern
- **Bottom Tab Navigation** - 4 tabs: Home, Progress, Community, Explore (Resources)
- **Slide-out Panels** - Full-screen slide-in views for Journal, AI Chat, Text My Ex, Ick List (see `SlideOutPanel` in ContentView.swift:1243)
- **Modal Sheets** - Settings, Achievements, Remember Why, Soothe exercises

### Key Components
- **TimeRingView** (ContentView.swift:524) - Animated circular progress rings synced to clock, displays days/hours/minutes/seconds
- **DataManager** (DataManager.swift:13) - Singleton managing all CoreData CRUD operations
- **PersistenceController** (Persistence.swift:10) - CoreData stack initialization

## Important Development Rules

### From .cursorrules

**Always follow these rules:**
- Add debug logs & comments for readability
- Explicitly state which rule(s) you're applying when making changes
- Ask follow-up questions until 95% confidence before making changes
- Ensure changes are likely to pass Apple App Store approval

**State Management:**
- Annotate view models with `@Observable`
- Do NOT use `@State` for view model observation - use `let model: MyModel` instead
- Use `@State` only for local view-managed state
- Use `@Environment` for app-wide or large-scope shared state
- Pass dependencies to child view constructors for reference types

**Code Quality:**
- Prefer simple solutions over complex ones
- Avoid code duplication - check for existing similar implementations
- Keep files under 200-300 lines - refactor when exceeding this
- No mocking or fake data for dev/prod environments
- Never overwrite .env without asking first

**SwiftUI Patterns:**
- Use lazy loading: `LazyVStack`, `LazyHStack`, `LazyVGrid` for performance
- Optimize `ForEach` loops with stable identifiers
- Implement proper error handling and propagation
- Use `@Binding` for two-way data flow between parent/child

**Project Structure:**
- All files go in `/heartspace` directory
- Main entry point: `heartspaceApp.swift`
- Do NOT create modules/packages - keep all files in same target
- Check if struct/class already exists before declaring new ones

**Testing:**
- Write unit tests for ViewModels and business logic in UnitTests folder
- Implement UI tests for critical flows in UITests folder
- Use Preview providers for rapid UI iteration

**Security:**
- Follow secure app development best practices
- Don't expose sensitive info in network requests
- Don't store sensitive info insecurely on device

## Product Requirements

Detailed product requirements and build steps (B-001 through B-013) are documented in `instructions.md/instructions.md`. Reference this file for:
- User stories (US-001 to US-013)
- Feature specifications (F-001 to F-015)
- Screen flows (S-001 to S-014)
- Data models (D-001 to D-012)
- Incremental build steps

## Key Code Locations

**Core Data Operations:**
- Profile management: `DataManager.swift:30-57`
- No-contact streak: `DataManager.swift:59-109`
- Journal CRUD: `DataManager.swift:218-287`
- Milestones: `DataManager.swift:289-377`
- AI chat: `DataManager.swift:491-583`

**UI Components:**
- Main dashboard: `ContentView.swift:231` (HomeView)
- Time ring animations: `ContentView.swift:524` (TimeRingView)
- Haptic feedback: `ContentView.swift:14` (triggerHapticFeedback)
- Toast notifications: `ContentView.swift:40` (ToastView)

**Persistence:**
- CoreData setup: `Persistence.swift:10`
- Data model: `heartspace.xcdatamodeld/heartspace.xcdatamodel/contents`
