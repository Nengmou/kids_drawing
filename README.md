# Little Artist

An iOS app that helps parents understand their children's drawings and artwork using AI-powered analysis. The app encourages kids to develop their artistic ideas, skills, and independent thinking through positive feedback and practical tips.

## Features

### 1. Photo Upload
- Take photos directly with the camera
- Choose existing artwork from the photo library
- Give each artwork a custom title

### 2. AI-Powered Drawing Analysis
Uses Claude AI (Anthropic's API) to provide:
- **What We See** - A parent-friendly summary of the artwork
- **Detailed Look** - In-depth description of artistic elements
- **Development Stage** - Where your child is on the artistic development scale (Scribbling through Realism)
- **Skills Assessment** - Ratings (1-5) across six skill areas:
  - Creativity
  - Color Use
  - Shape Recognition
  - Storytelling
  - Fine Motor Skills
  - Spatial Awareness
- **Emotional Themes** - Emotions and themes expressed in the artwork

### 3. Progress Tracking
- Compare first and latest artwork side-by-side
- Track skill development over time with trend indicators
- View development stage progression
- See overall statistics (total artworks, average skills, days tracked)

### 4. Positive Feedback & Tips
- Encouraging, specific positive feedback for every drawing
- Personalized message for the child
- Three actionable, fun tips for encouraging further development
- All feedback is constructive and growth-oriented

## Setup

### Requirements
- iOS 17.0+
- Xcode 15.0+
- An Anthropic API key (for drawing analysis)

### Getting Started

1. Clone the repository
2. Open `LittleArtist.xcodeproj` in Xcode (or use Swift Package Manager)
3. Build and run on your device or simulator
4. Create a child profile during onboarding
5. Go to **Settings** and enter your Anthropic API key
6. Start adding artwork!

### Getting an API Key
1. Visit [console.anthropic.com](https://console.anthropic.com)
2. Create an account and generate an API key
3. Enter the key in the app's Settings tab

## Architecture

The app is built with SwiftUI and follows the MVVM pattern:

```
LittleArtist/
├── App/
│   └── LittleArtistApp.swift          # App entry point
├── Models/
│   ├── Drawing.swift                   # Drawing, analysis, and skill models
│   └── ChildProfile.swift              # Child profile and progress models
├── ViewModels/
│   ├── DrawingStore.swift              # Drawing state management
│   └── ProfileStore.swift              # Profile state management
├── Views/
│   ├── ContentView.swift               # Root view with tab navigation
│   ├── Home/
│   │   ├── HomeView.swift              # Main dashboard
│   │   ├── OnboardingView.swift        # First-time setup
│   │   └── ProfilePickerView.swift     # Switch between profiles
│   ├── Upload/
│   │   └── UploadView.swift            # Photo capture/selection
│   ├── Analysis/
│   │   └── AnalysisView.swift          # Drawing analysis display
│   ├── Gallery/
│   │   └── GalleryView.swift           # Artwork gallery with search
│   ├── Progress/
│   │   └── ProgressView.swift          # Progress tracking dashboard
│   ├── Settings/
│   │   └── SettingsView.swift          # App settings and API key
│   └── Components/
│       ├── ImagePicker.swift           # Camera and photo library
│       ├── SkillBar.swift              # Animated skill level bar
│       ├── DrawingCard.swift           # Artwork thumbnail card
│       └── EmojiPicker.swift           # Avatar emoji selector
├── Services/
│   ├── DrawingAnalysisService.swift    # Claude API integration
│   ├── ImageStorageService.swift       # Local image storage
│   └── PersistenceService.swift        # JSON data persistence
├── Extensions/
│   └── Date+Extensions.swift           # Date formatting helpers
└── Resources/
    └── Assets.xcassets                 # App icons and colors
```

## Data Storage

All data is stored locally on the device:
- **Drawings & Profiles**: JSON files in the app's Documents directory
- **Images**: JPEG files in a dedicated `DrawingImages` folder
- **API Key**: UserDefaults (stored locally, never transmitted except to Anthropic's API)

## Multiple Children Support

The app supports multiple child profiles, each with:
- Custom name, age, and emoji avatar
- Separate artwork galleries
- Independent progress tracking
- Age-appropriate analysis

## Privacy

- All data stays on-device
- Images are only sent to the Anthropic API for analysis (not stored on any server)
- No analytics or tracking
- API key stored locally
