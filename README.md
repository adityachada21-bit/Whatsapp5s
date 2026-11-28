# WhatsApp5s - Native iPhone 5s WhatsApp Client

A lightweight native iOS application for iPhone 5s (iOS 12.5.8) that connects to a WhatsApp bridge running on an Ubuntu NAS.

## Overview

This is a genuine native iOS application built with:
- **Language**: Swift
- **UI Framework**: UIKit (programmatic layouts)
- **iOS Deployment Target**: 12.0
- **Minimum Device**: iPhone 5s

## Architecture

```
WhatsApp5s/
├── WhatsApp5s/
│   ├── App/
│   │   └── AppDelegate.swift          # Application entry point
│   ├── Models/
│   │   ├── Chat.swift                 # Chat model
│   │   └── APIResponse.swift          # API response models
│   ├── Services/
│   │   ├── APIClient.swift            # HTTP communication
│   │   ├── AuthenticationService.swift  # Keychain-based auth
│   │   ├── WhatsAppService.swift      # WhatsApp API service
│   │   └── KeychainService.swift    # Secure token storage
│   ├── ViewControllers/
│   │   └── ChatListViewController.swift  # Main chat list screen
│   ├── Views/
│   │   └── ChatTableViewCell.swift    # Custom table view cell
│   ├── Resources/
│   │   ├── Info.plist
│   │   └── LaunchScreen.storyboard
│   └── Configuration/
│       └── Example.xcconfig           # Example configuration
├── .github/
│   └── workflows/
│       └── ios-build.yml              # GitHub Actions CI/CD
├── .gitignore
├── Package.swift                      # Swift Package Manager
└── README.md
```

## Current Features (Milestone 1)

### Chat List Screen
- Native UITableView for chat display
- Contact/group names
- Unread message count badges
- Pinned and muted indicators
- Pull-to-refresh functionality
- Loading state indicator
- Empty state when no chats
- Network error state with retry option

### API Client
- Configurable base URL for the NAS bridge
- Bearer token authentication via iOS Keychain
- Supported endpoints:
  - `GET /health` - Health check
  - `GET /api/v1/status` - Connection status
  - `GET /api/v1/chats` - List of chats
- 30-second request timeout
- Proper error handling

### Credential Storage
- API token stored securely in iOS Keychain
- No hardcoded tokens in source code
- Token never logged or exposed in error messages

## Requirements

### For Development/Testing
1. iPhone 5s or later with iOS 12.0+
2. Xcode 14+ (for building)
3. Sideloadly or similar tool for installation
4. Your Apple ID credentials

### NAS Bridge Configuration
Before using the app:
1. Ensure your WhatsApp Web linked device session is active on the NAS
2. Obtain your API token from the bridge service
3. Configure the token in the app (via Keychain)

## Building

### Local Build (macOS Required)

```bash
cd WhatsApp5s
xcodebuild -workspace WhatsApp5s.xcworkspace -scheme WhatsApp5s -configuration Release -destination 'platform=iOS Simulator,name=iPhone 8' build
```

### GitHub Actions Build

The project includes a GitHub Actions workflow that:
- Runs on macOS runner with Xcode
- Builds for generic iOS device
- Produces an unsigned build artifact
- Uploads artifact for signing

## Installation on iPhone 5s

Since this is an unsigned build, you'll need to:

1. **Using Sideloadly**:
   - Download and install Sideloadly
   - Connect your iPhone 5s via USB
   - Open Sideloadly
   - Drag the built `.ipa` file onto Sideloadly
   - Enter your Apple ID credentials
   - Click "Start" to sideload

2. **Using AltStore** (alternative):
   - Install AltServer on your computer
   - Connect iPhone and trust the computer
   - Install AltStore on your iPhone
   - Use AltStore to install the app

## Configuration

### Setting Your API Token

The API token should be stored in the iOS Keychain. During development, you can:

1. Use the Keychain Access app on macOS
2. Or implement a simple settings screen to input the token

**Never commit your actual API token to the repository.**

### Base URL

The default base URL is configured for the NAS:
```
https://vsquarenas.taild7039f.ts.net
```

## Security

- API tokens are stored in iOS Keychain (encrypted, secure enclave on supported devices)
- No credentials in version control
- HTTPS communication with the NAS
- Request timeout prevents long-running connections

## Limitations

- This is an iOS 12-specific build; modern APIs requiring iOS 13+ are not used
- No message history or sending functionality in this milestone
- Designed for iPhone 5s hardware constraints (limited RAM, CPU)

## Future Enhancements

Planned features for future milestones:
- Message history retrieval
- Sending text messages
- Media support (images, videos, documents)
- Push notifications
- Contact list synchronization

## Disclaimer

This application is a third-party client and is **not officially affiliated with WhatsApp**. WhatsApp is a trademark of Meta Platforms, Inc. This app uses the WhatsApp Web API protocol for communication but is not an official WhatsApp product.