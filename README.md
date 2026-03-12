# ✍️ AI Tone Rewriter — iOS

An iOS custom keyboard that rewrites your messages with the perfect tone — works in any messaging app.

![iOS](https://img.shields.io/badge/iOS-16.0%2B-blue) ![Swift](https://img.shields.io/badge/Swift-5.9-orange) ![License](https://img.shields.io/badge/License-MIT-yellow)

> **Also available on Android:** [AiToneRewriter (Android)](https://github.com/utkarsh26101998/AiToneRewriter)

## How It Works

Unlike Android (which uses a floating overlay), iOS doesn't allow apps to draw over other apps. Instead, this app provides a **Custom Keyboard Extension** that integrates directly into the keyboard area:

```
1. Type a message in WhatsApp / Telegram / iMessage / any app
2. Switch to the "Tone Rewriter" keyboard (🌐 button)
3. Tap a tone from the scrollable bar (e.g. 💼 Professional)
4. Your message is instantly rewritten and replaced!
```

## Features

- **Custom Keyboard** — Works in every app that has a text input field
- **8 Tone Modes** — Professional, Friendly, Funny, Romantic, Flirty, Polite, Short & Crisp, Assertive
- **One-Tap Rewrite** — Select a tone and your message is instantly rewritten
- **Auto-Replace** — Rewritten text automatically replaces the original
- **Privacy First** — No messages stored, no logging, text processed only on-demand
- **Shared API Key** — Set your OpenAI key once in the app, keyboard extension uses it via App Groups

## Architecture

```
┌─────────────────────────────────────────┐
│              Main App (SwiftUI)          │
│  ┌─────────────────────────────────────┐ │
│  │  Onboarding + Setup Instructions    │ │
│  │  API Key Configuration              │ │
│  │  Tone Preview                       │ │
│  └─────────────────────────────────────┘ │
│         │ App Groups (shared storage)    │
│         ▼                                │
│  ┌─────────────────────────────────────┐ │
│  │  Keyboard Extension (UIKit)         │ │
│  │  ┌───────────────────────────────┐  │ │
│  │  │ Tone Bar (scrollable moods)   │  │ │
│  │  │ 💼 😊 😂 ❤️ 😏 🙏 ⚡ 💪      │  │ │
│  │  └───────────────────────────────┘  │ │
│  │  ┌───────────────────────────────┐  │ │
│  │  │ Utility Bar (🌐 space ⌫ ↵)   │  │ │
│  │  └───────────────────────────────┘  │ │
│  └─────────────────────────────────────┘ │
└─────────────────────────────────────────┘
         │
         ▼ OpenAI API
   ┌──────────────┐
   │  GPT-4o-mini  │
   └──────────────┘
```

## Project Structure

```
AiToneRewriterIOS/
├── AiToneRewriterIOS/              # Main App Target
│   ├── App.swift                   # SwiftUI app entry point
│   ├── Views/
│   │   └── ContentView.swift       # Onboarding, setup, API key config
│   ├── Info.plist
│   ├── AiToneRewriterIOS.entitlements
│   └── Assets.xcassets/
├── ToneKeyboard/                   # Keyboard Extension Target
│   ├── KeyboardViewController.swift # Custom keyboard with tone bar
│   ├── Info.plist                  # Extension config (RequestsOpenAccess)
│   └── ToneKeyboard.entitlements
├── Shared/                         # Shared between both targets
│   ├── Mood.swift                  # 8 tone definitions with AI prompts
│   └── AIRewriteEngine.swift       # OpenAI API integration
└── AiToneRewriterIOS.xcodeproj/
```

## Setup Instructions

### Prerequisites

- **Xcode 15+**
- **iOS 16.0+** device (keyboard extensions don't work well in Simulator)
- **OpenAI API Key** ([Get one here](https://platform.openai.com/api-keys))
- **Apple Developer Account** (for App Groups entitlement)

### Step 1: Clone & Open

```bash
git clone https://github.com/utkarsh26101998/AiToneRewriterIOS.git
cd AiToneRewriterIOS
open AiToneRewriterIOS.xcodeproj
```

### Step 2: Configure Signing

1. In Xcode, select the **AiToneRewriterIOS** target → Signing & Capabilities
2. Select your **Team**
3. Xcode will auto-create the App ID
4. Do the same for the **ToneKeyboard** target
5. Ensure both targets have the **App Groups** capability with `group.com.utkarsh.aitonerewriter`

### Step 3: Build & Run

1. Connect your iPhone
2. Select your device as the build target
3. Press **Cmd + R** to build and run
4. The main app will open — enter your OpenAI API key and save it

### Step 4: Enable the Keyboard

1. Go to **Settings → General → Keyboard → Keyboards → Add New Keyboard**
2. Select **Tone Rewriter**
3. Tap **Tone Rewriter** in the list → Enable **Allow Full Access**
4. Confirm when prompted (required for network access to OpenAI API)

### Step 5: Use It!

1. Open any messaging app (WhatsApp, iMessage, Telegram, etc.)
2. Tap the text input field
3. Press the **🌐** globe button to switch keyboards
4. Select **Tone Rewriter**
5. Type your message using the system keyboard, then switch to Tone Rewriter
6. Tap a tone button (e.g. **💼 Professional**)
7. Watch your message get rewritten!

## Available Tones

| Tone | Emoji | Description |
|------|-------|-------------|
| Professional | 💼 | Formal, business-appropriate |
| Friendly | 😊 | Warm, approachable |
| Funny | 😂 | Witty, humorous |
| Romantic | ❤️ | Sweet, heartfelt |
| Flirty | 😏 | Playful, charming |
| Polite | 🙏 | Courteous, respectful |
| Short & Crisp | ⚡ | Concise, direct |
| Assertive | 💪 | Confident, commanding |

## Platform Comparison

| Feature | Android | iOS |
|---------|---------|-----|
| Trigger | Floating bubble overlay | Custom keyboard |
| Text capture | AccessibilityService | textDocumentProxy |
| Text replace | AccessibilityService | deleteBackward + insertText |
| Works in all apps | Yes | Yes (with keyboard) |
| Background service | Yes | No (extension lifecycle) |
| UX | Tap bubble → select tone | Switch keyboard → select tone |

## Privacy

- **No messages are stored** — ever
- **No logging** of user text
- Text is only captured when you explicitly tap a tone
- API calls use HTTPS encryption
- API key stored on-device via App Groups (never transmitted except to OpenAI)
- No analytics or tracking

## Tech Stack

- **Language**: Swift 5.9
- **UI**: SwiftUI (main app) + UIKit (keyboard extension)
- **Min iOS**: 16.0
- **AI**: OpenAI GPT-4o-mini
- **HTTP**: URLSession (native)
- **Data Sharing**: App Groups + UserDefaults

## Troubleshooting

**Keyboard doesn't appear in the list:**
- Make sure you built and ran the app on a real device (not Simulator)
- Go to Settings → General → Keyboard → Keyboards → Add New Keyboard

**"Full Access" warning:**
- Full Access is required for the keyboard to make network calls to OpenAI
- Without it, the keyboard will show but cannot rewrite text

**Text not being captured:**
- Some apps limit `textDocumentProxy` access
- Try typing in Notes or Messages first to verify it works

**API errors:**
- Verify your API key is correct in the main app
- Check you have credits on your OpenAI account

## License

MIT License — feel free to use, modify, and distribute.
