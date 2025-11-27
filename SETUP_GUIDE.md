# Women's Den Mobile App - Setup Guide

## Overview

This is the official Flutter mobile application for Women's Den ERP system. The app provides customers with access to:

- 🏋️ **The Ring** - Gym & Fitness (Classes, PT, Circuit Training)
- 💆 **The Olive Room** - Spa & Wellness
- 👶 **Childcare Services** - Kids care and activities
- 🛍️ **The Edit Collection** - Shopping & Products
- 💬 **Real-time Chat** - Customer support
- 🎁 **Loyalty & Rewards** - Points and redemptions
- 🎟️ **Vouchers** - Guest passes and promotions
- 🤝 **Referral System** - Refer friends and earn rewards

---

## Prerequisites

Before you begin, ensure you have the following installed:

- **Flutter SDK** (3.0.0 or higher)
  - Download from: https://flutter.dev/docs/get-started/install
- **Dart SDK** (included with Flutter)
- **Android Studio** (for Android development)
  - Download from: https://developer.android.com/studio
- **Xcode** (for iOS development - macOS only)
  - Download from Mac App Store
- **Git** (for version control)
- **Backend Server** running (Women's Den ERP backend)

---

## Quick Start

### 1. Clone the Repository

```bash
cd womensden-erp/mobile-app
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Configure Environment

#### Option A: Using Environment Variables (Recommended for Production)

Create a `.env` file in the project root:

```env
ENV=development
API_BASE_URL=http://192.168.1.100:5000/api/v1
SOCKET_URL=http://192.168.1.100:5000
```

Run with environment variables:
```bash
flutter run --dart-define=ENV=development \
  --dart-define=API_BASE_URL=http://192.168.1.100:5000/api/v1 \
  --dart-define=SOCKET_URL=http://192.168.1.100:5000
```

#### Option B: Direct Configuration (For Development)

Edit `lib/config/env_config.dart` and update the URLs:

```dart
static const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://YOUR_COMPUTER_IP:5000/api/v1', // ← Change this
);

static const String socketUrl = String.fromEnvironment(
  'SOCKET_URL',
  defaultValue: 'http://YOUR_COMPUTER_IP:5000', // ← Change this
);
```

**Finding Your Computer's IP Address:**

- **macOS/Linux**: Run `ifconfig` or `ip addr` in terminal
- **Windows**: Run `ipconfig` in command prompt
- Look for your local network IP (usually starts with 192.168.x.x or 10.x.x.x)

⚠️ **Important**: Do NOT use `localhost` or `127.0.0.1` when testing on physical devices or emulators, as they refer to the device itself, not your computer!

### 4. Start the Backend Server

Before running the mobile app, ensure the backend is running:

```bash
cd ../womens-den-software
npm start
```

The backend should be running on `http://localhost:5000`

### 5. Run the App

```bash
flutter run
```

Or select a specific device:
```bash
flutter devices  # List available devices
flutter run -d <device-id>
```

---

## Configuration Details

### API Endpoints

The app connects to the following backend endpoints:

- **Base URL**: `http://YOUR_IP:5000/api/v1`
- **Socket URL**: `http://YOUR_IP:5000` (for real-time chat)

All API endpoints are defined in:
- `lib/constants/api_constants.dart`
- `lib/config/env_config.dart`

### Firebase Configuration

The app uses Firebase for:
- Push notifications (FCM)
- Cloud messaging
- Analytics (optional)

Firebase is already configured in:
- `lib/firebase_options.dart`
- iOS: `ios/Runner/GoogleService-Info.plist`
- Android: `android/app/google-services.json`

If you need to reconfigure Firebase:
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create/select your project
3. Download configuration files
4. Run `flutterfire configure`

---

## Features & Navigation

### Main Screens

1. **Home Screen** (`/main`)
   - Dashboard with quick access to all services
   - Chat button with unread message badge
   - Notifications
   - Membership status

2. **Bookings Screen** (`/bookings`)
   - View all your bookings (Gym, Spa, Childcare)
   - Filter by date and type
   - Cancel/reschedule bookings

3. **Shop Screen** (`/shop`)
   - Browse products
   - Shopping cart
   - Order history
   - Wishlist

4. **Profile Screen** (`/profile`)
   - User profile
   - Settings
   - Logout

5. **Chat Screen** (`/chat`)
   - Real-time messaging
   - Support conversations
   - Typing indicators
   - Read receipts

### Feature Screens

- **Gym** (`/gym`) - Classes, circuit queue, PT bookings
- **Spa** (`/spa`) - Treatments, therapists, bookings
- **Childcare** (`/childcare`) - Add children, book sessions
- **Trainers** (`/trainers`) - Browse personal trainers
- **PT Bookings** (`/pt-bookings`) - Manage PT sessions
- **Referrals** (`/referrals`) - Referral codes and rewards
- **Loyalty** - Points and rewards (accessed via profile)
- **Membership** - Upgrade options (accessed via profile)
- **Vouchers** - Guest passes (accessed via profile)

---

## State Management

The app uses **Provider** for state management with the following providers:

- `AuthProvider` - Authentication state
- `ChatProvider` - Real-time chat
- `GymProvider` - Gym classes and bookings
- `SpaProvider` - Spa treatments and appointments
- `ShopProvider` - Products and cart
- `ChildcareProvider` - Children and bookings
- `PTBookingProvider` - Personal training
- `ReferralProvider` - Referrals
- `MembershipProvider` - Membership management
- `LoyaltyProvider` - Loyalty points

All providers are initialized in `lib/main.dart`.

---

## Testing

### Test Accounts

Use these test credentials to log in:

```
Email: test@womensden.com
Password: test123
```

(You can also register a new account in the app)

### Testing Real-time Chat

1. Log in to the mobile app
2. Tap the chat icon in the home screen header
3. Create a new support conversation
4. Open the admin panel or employee portal
5. Send messages from both sides to test real-time sync

### Testing on Physical Device

1. Connect your device via USB
2. Enable USB debugging (Android) or trust computer (iOS)
3. Run `flutter devices` to verify connection
4. Run `flutter run -d <device-id>`

**Important**: Update `env_config.dart` with your computer's IP address!

---

## Troubleshooting

### Issue: "Connection refused" or "Network error"

**Solution**:
- Verify backend is running: `curl http://localhost:5000/api/v1/health`
- Check that you're using your computer's IP, not `localhost`
- Ensure firewall allows connections on port 5000
- Verify mobile device is on the same Wi-Fi network

### Issue: "Socket connection failed"

**Solution**:
- Check `socket_service.dart` is using correct URL
- Verify Socket.IO server is running on backend
- Check browser console at `http://YOUR_IP:5000` for Socket.IO info

### Issue: "Firebase error" or "FCM token failed"

**Solution**:
- This is expected on iOS simulator (APNS not supported)
- The error is silently caught and won't break the app
- Push notifications will work on physical devices with proper Firebase setup

### Issue: Chat messages not appearing

**Solution**:
- Verify Socket.IO connection is established (check logs)
- Ensure user is logged in before initializing chat
- Check network inspector for WebSocket connection
- Restart the app to re-establish connection

### Issue: Images not loading

**Solution**:
- Verify image URLs are absolute, not relative
- Check network connectivity
- Clear app cache and restart

---

## Building for Production

### Android APK/AAB

```bash
# Build APK (for testing)
flutter build apk --release

# Build App Bundle (for Google Play)
flutter build appbundle --release
```

Output: `build/app/outputs/`

### iOS IPA

```bash
# Build for iOS
flutter build ios --release

# Archive in Xcode for App Store
open ios/Runner.xcworkspace
```

Then use Xcode's Archive feature.

### Environment-Specific Builds

```bash
# Production build
flutter build apk --release \
  --dart-define=ENV=production \
  --dart-define=API_BASE_URL=https://api.womensden.com/api/v1 \
  --dart-define=SOCKET_URL=https://api.womensden.com

# Staging build
flutter build apk --release \
  --dart-define=ENV=staging \
  --dart-define=API_BASE_URL=https://staging-api.womensden.com/api/v1 \
  --dart-define=SOCKET_URL=https://staging-api.womensden.com
```

---

## Project Structure

```
mobile-app/
├── lib/
│   ├── config/              # App configuration
│   │   ├── app_theme.dart   # Theme colors & styles
│   │   └── env_config.dart  # Environment variables
│   │
│   ├── constants/           # App constants
│   │   └── api_constants.dart
│   │
│   ├── models/              # Data models (15 files)
│   │   ├── user_model.dart
│   │   ├── chat_model.dart
│   │   └── ...
│   │
│   ├── providers/           # State management (13 files)
│   │   ├── auth_provider.dart
│   │   ├── chat_provider.dart
│   │   └── ...
│   │
│   ├── screens/             # UI screens (32 files)
│   │   ├── auth/
│   │   ├── home/
│   │   ├── chat/
│   │   ├── gym/
│   │   ├── spa/
│   │   └── ...
│   │
│   ├── services/            # Business logic (23 files)
│   │   ├── api_service.dart
│   │   ├── auth_service.dart
│   │   ├── chat_service.dart
│   │   ├── socket_service.dart
│   │   └── ...
│   │
│   ├── utils/               # Utility functions
│   │
│   ├── widgets/             # Reusable components
│   │
│   └── main.dart            # App entry point
│
├── android/                 # Android native code
├── ios/                     # iOS native code
├── assets/                  # Images, fonts, etc.
└── pubspec.yaml            # Dependencies
```

---

## Key Dependencies

```yaml
# State Management
provider: ^6.1.2

# HTTP & API
dio: ^5.7.0
http: ^1.2.2

# Real-time Communication
socket_io_client: ^2.0.3+1

# Storage
flutter_secure_storage: ^9.2.2
shared_preferences: ^2.3.4

# Firebase
firebase_core: ^3.8.0
firebase_messaging: ^15.1.4

# Payments
flutter_stripe: ^11.2.0

# UI
cached_network_image: ^3.4.1
shimmer: ^3.0.0
```

See `pubspec.yaml` for complete list.

---

## Environment Variables Reference

| Variable | Description | Default | Example |
|----------|-------------|---------|---------|
| `ENV` | Environment name | `development` | `production` |
| `API_BASE_URL` | Backend API URL | `http://localhost:5000/api/v1` | `https://api.womensden.com/api/v1` |
| `SOCKET_URL` | Socket.IO server URL | `http://localhost:5000` | `https://api.womensden.com` |

---

## Chat System Integration

The chat system is fully integrated and works as follows:

1. **Initialization**: Chat is automatically initialized when user logs in
2. **Socket Connection**: WebSocket connection established via Socket.IO
3. **Real-time Updates**: Messages, typing indicators, read receipts
4. **Persistence**: Messages cached locally and synced with server
5. **Unread Counts**: Badge displayed on chat icon in home screen

**Technical Details**:
- Socket.IO connection: `lib/services/socket_service.dart`
- Chat provider: `lib/providers/chat_provider.dart`
- Chat screens: `lib/screens/chat/`
- API endpoints: `/chat/*` routes

---

## Support & Documentation

- **Backend API Docs**: Check `womens-den-software/README.md`
- **Flutter Docs**: https://flutter.dev/docs
- **Socket.IO**: https://socket.io/docs/v4/
- **Provider State Management**: https://pub.dev/packages/provider

---

## License

Proprietary - Women's Den ERP System

---

## Changelog

### Version 1.0.0 (Current)

**Features**:
- ✅ Complete authentication flow
- ✅ Real-time chat integration
- ✅ Gym classes and PT booking
- ✅ Spa treatments and booking
- ✅ Childcare management
- ✅ E-commerce shopping
- ✅ Loyalty and rewards
- ✅ Vouchers system
- ✅ Referral program
- ✅ Push notifications
- ✅ Biometric authentication
- ✅ Payment integration (Stripe + Paynow)

**Improvements**:
- Environment configuration system
- Chat integrated into main navigation
- Unread message badges
- Enhanced error handling
- Smart caching system
- Offline capability

---

## Quick Reference

### Common Commands

```bash
# Run app
flutter run

# Hot reload (while app is running)
r

# Hot restart (while app is running)
R

# Clear cache and rebuild
flutter clean && flutter pub get && flutter run

# Check for issues
flutter doctor

# Analyze code
flutter analyze

# Run tests
flutter test

# Build release APK
flutter build apk --release

# View logs
flutter logs
```

### Important Files to Configure

1. `lib/config/env_config.dart` - API URLs
2. `lib/firebase_options.dart` - Firebase config
3. `android/app/build.gradle` - Android settings
4. `ios/Runner/Info.plist` - iOS settings

---

**Happy Coding! 🚀**
