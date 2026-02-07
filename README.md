# Little Artist

An iOS app that helps parents understand their children's drawings and artwork using AI-powered analysis. The app encourages kids to develop their artistic ideas, skills, and independent thinking through positive feedback and practical tips.

## Features

### 1. Photo Upload
- Take photos directly with the camera
- Choose existing artwork from the photo library
- Give each artwork a custom title

### 2. AI-Powered Drawing Analysis
Uses Claude AI (via a backend proxy) to provide:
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

## Architecture

The app has two parts: an iOS frontend and a lightweight Node.js backend.

```
┌──────────────────┐        ┌──────────────────┐        ┌──────────────┐
│   iOS App        │ ──────>│  Backend Server   │ ──────>│  Claude API  │
│  (SwiftUI)       │<────── │  (Express.js)     │<────── │  (Anthropic) │
│                  │        │                   │        │              │
│  - Upload photo  │        │  - Holds API key  │        │  - Vision    │
│  - View analysis │        │  - Rate limiting  │        │  - Analysis  │
│  - Track progress│        │  - Image resize   │        │  - Feedback  │
└──────────────────┘        └──────────────────┘        └──────────────┘
```

Users never need an API key. You (the developer) hold the single API key on the server.

## Setup

### Backend Server

#### Requirements
- Node.js 18+
- An Anthropic API key

#### Deploy

1. Get your API key at [console.anthropic.com](https://console.anthropic.com)

2. Deploy to any hosting platform:

   **Railway (recommended - easiest):**
   ```bash
   cd backend
   # Connect to Railway and deploy
   # Set environment variables in Railway dashboard:
   #   ANTHROPIC_API_KEY=sk-ant-...
   #   APP_SECRET=<generate-a-random-string>
   ```

   **Docker (any cloud):**
   ```bash
   cd backend
   docker build -t little-artist-backend .
   docker run -p 3000:3000 \
     -e ANTHROPIC_API_KEY=sk-ant-... \
     -e APP_SECRET=your-secret \
     little-artist-backend
   ```

   **Local development:**
   ```bash
   cd backend
   cp .env.example .env
   # Edit .env with your API key
   npm install
   npm run dev
   ```

3. Note your server URL (e.g., `https://little-artist-api.railway.app`)

### iOS App

#### Requirements
- macOS with Xcode 15.0+
- iOS 17.0+ device or simulator

#### Configure

1. Open `LittleArtist/Services/DrawingAnalysisService.swift`
2. Set `baseURL` to your deployed backend URL
3. Set `appSecret` to match your server's `APP_SECRET`
4. Build and run

#### For users
Users just open the app - no setup, no API key, no account needed:
1. Create a child profile during onboarding
2. Start adding artwork!

## Project Structure

```
├── backend/                              # Backend proxy server
│   ├── src/
│   │   ├── server.js                     # Express server with middleware
│   │   ├── analyze.js                    # Claude API integration & prompts
│   │   └── image.js                      # Image upload & compression
│   ├── Dockerfile                        # Container deployment
│   ├── package.json
│   └── .env.example                      # Environment variable template
│
├── LittleArtist/                         # iOS app
│   ├── App/
│   │   └── LittleArtistApp.swift         # App entry point
│   ├── Models/
│   │   ├── Drawing.swift                 # Drawing, analysis, skill models
│   │   └── ChildProfile.swift            # Child profile and progress models
│   ├── ViewModels/
│   │   ├── DrawingStore.swift            # Drawing state management
│   │   └── ProfileStore.swift            # Profile state management
│   ├── Views/
│   │   ├── ContentView.swift             # Root view with tab navigation
│   │   ├── Home/                         # Dashboard, onboarding, profiles
│   │   ├── Upload/                       # Photo capture and selection
│   │   ├── Analysis/                     # Drawing analysis display
│   │   ├── Gallery/                      # Searchable artwork gallery
│   │   ├── Progress/                     # Progress tracking dashboard
│   │   ├── Settings/                     # App settings
│   │   └── Components/                   # Reusable UI components
│   ├── Services/
│   │   ├── DrawingAnalysisService.swift  # Backend API client
│   │   ├── ImageStorageService.swift     # Local image storage
│   │   └── PersistenceService.swift      # JSON data persistence
│   ├── Extensions/
│   │   └── Date+Extensions.swift         # Date formatting helpers
│   └── Resources/
│       └── Assets.xcassets               # App icons and colors
│
└── LittleArtist.xcodeproj               # Xcode project
```

## Security

- **API key** is only on the server, never in the app binary
- **App secret** header prevents unauthorized use of your server
- **Rate limiting** (30 requests/hour per IP) prevents abuse
- **Helmet.js** sets security headers
- **Image validation** rejects non-image uploads
- **Image compression** server-side reduces bandwidth and API costs

## Data Storage

All user data is stored locally on the device:
- **Drawings & Profiles**: JSON files in the app's Documents directory
- **Images**: JPEG files in a dedicated `DrawingImages` folder
- No user accounts, no server-side storage

## Cost Estimate

| Usage | Monthly API cost |
|---|---|
| 10 drawings/month | ~$0.10-0.30 |
| 100 drawings/month | ~$1-3 |
| 1,000 drawings/month | ~$10-30 |

Backend hosting: free tier on Railway/Render/Fly.io is sufficient for personal use.

## Privacy

- All user data stays on-device
- Images are sent to the backend for analysis only (not stored)
- The backend proxies to Anthropic's API and discards the image immediately
- No analytics, no tracking, no user accounts
- No data collection from children (COPPA-friendly)
