# Women's Den Mobile App 📱

**Official Flutter mobile application for Women's Den ERP System**

[![Flutter](https://img.shields.io/badge/Flutter-3.0%2B-blue)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.0%2B-blue)](https://dart.dev)
[![License](https://img.shields.io/badge/License-Proprietary-red)]()

---

## ✨ Features

### 🏋️ **The Ring - Gym & Fitness**
- Browse and book gym classes
- Personal training (PT) bookings
- Circuit training queue management
- Workout tracking and history
- Leaderboards and achievements

### 💆 **The Olive Room - Spa & Wellness**
- Browse spa treatments
- Book appointments with therapists
- View treatment history
- Progress photo tracking
- Skin analysis reports

### 👶 **Childcare Services**
- Manage children profiles
- Book childcare sessions
- Real-time check-in/check-out
- Activity updates
- Medical information management

### 🛍️ **The Edit Collection - Shop**
- Browse products with categories
- Shopping cart and checkout
- Order tracking
- Wishlist management
- Product search and filters

### 💬 **Real-time Chat**
- Live customer support
- Multiple business unit support
- Typing indicators
- Read receipts
- Message history

### 🎁 **Loyalty & Rewards**
- Earn and track loyalty points
- Redeem rewards
- View transaction history
- Tier-based benefits

### 🎟️ **Additional Features**
- Guest passes and vouchers
- Referral program
- Membership management
- Push notifications
- Biometric authentication
- Stripe + Paynow payment integration

---

## 🚀 Quick Start

### Prerequisites

- Flutter SDK 3.0+
- Dart SDK 3.0+
- Android Studio / Xcode
- Backend server running

### One-Command Setup

```bash
# Make the configuration script executable (first time only)
chmod +x configure.sh

# Run the configuration script
./configure.sh
```

This script will:
1. ✅ Detect your local IP address
2. ✅ Configure API endpoints
3. ✅ Install dependencies
4. ✅ Prepare the app for running

### Manual Setup

1. **Install Dependencies**
   ```bash
   flutter pub get
   ```

2. **Configure API Endpoints**

   Edit `lib/config/env_config.dart`:
   ```dart
   static const String apiBaseUrl = 'http://YOUR_IP:5000/api/v1';
   static const String socketUrl = 'http://YOUR_IP:5000';
   ```

   Replace `YOUR_IP` with your computer's local IP address.

3. **Start Backend Server**
   ```bash
   cd ../womens-den-software
   npm start
   ```

4. **Run the App**
   ```bash
   flutter run
   ```

---

## 📖 Documentation

📚 **[Complete Setup Guide](SETUP_GUIDE.md)** - Detailed documentation including:
- Installation instructions
- Configuration options
- Environment variables
- Troubleshooting
- Building for production
- Project structure

🎫 **[Check-In & Voucher Guide](CHECKIN_VOUCHER_GUIDE.md)** - Feature documentation:
- Check-in system (Gym, PT, Spa, Childcare)
- Voucher redemption flow
- QR code scanning
- Guest pass purchase
- API endpoint reference
- Implementation status

---

## 🛠️ Configuration

### Finding Your IP Address

**macOS/Linux:**
```bash
ifconfig
# Look for inet under en0 or wlan0
```

**Windows:**
```cmd
ipconfig
# Look for IPv4 Address
```

### Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `ENV` | Environment | `development` |
| `API_BASE_URL` | Backend API URL | `http://localhost:5000/api/v1` |
| `SOCKET_URL` | Socket.IO URL | `http://localhost:5000` |

### Run with Custom Environment

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.100:5000/api/v1 \
  --dart-define=SOCKET_URL=http://192.168.1.100:5000
```

---

## 🎨 App Architecture

```
mobile-app/
├── lib/
│   ├── config/          # Configuration (theme, environment)
│   ├── constants/       # API constants
│   ├── models/          # Data models (15 files)
│   ├── providers/       # State management (13 providers)
│   ├── screens/         # UI screens (32 screens)
│   ├── services/        # Business logic (23 services)
│   ├── utils/           # Utilities
│   ├── widgets/         # Reusable components
│   └── main.dart        # App entry point
├── android/             # Android config
├── ios/                 # iOS config
└── assets/              # Images, fonts
```

### State Management

Using **Provider** pattern with 13 providers:

- `AuthProvider` - Authentication
- `ChatProvider` - Real-time messaging
- `GymProvider` - Gym bookings
- `SpaProvider` - Spa appointments
- `ShopProvider` - E-commerce
- `ChildcareProvider` - Childcare
- `PTBookingProvider` - Personal training
- `ReferralProvider` - Referrals
- `MembershipProvider` - Memberships
- `LoyaltyProvider` - Loyalty points
- And more...

---

## 🔧 Key Technologies

| Technology | Purpose |
|------------|---------|
| **Flutter** | Cross-platform framework |
| **Provider** | State management |
| **Dio** | HTTP client |
| **Socket.IO** | Real-time communication |
| **Firebase** | Push notifications |
| **Stripe** | Payment processing |
| **FlutterSecureStorage** | Secure token storage |

---

## 📱 Testing

### Test Credentials

```
Email: test@womensden.com
Password: test123
```

### Run Tests

```bash
flutter test
```

### Debug on Device

```bash
# List devices
flutter devices

# Run on specific device
flutter run -d <device-id>

# Hot reload (while running)
press 'r'

# Hot restart
press 'R'
```

---

## 🏗️ Building for Production

### Android

```bash
# Build APK
flutter build apk --release

# Build App Bundle (for Play Store)
flutter build appbundle --release
```

### iOS

```bash
# Build for iOS
flutter build ios --release

# Then archive in Xcode for App Store
open ios/Runner.xcworkspace
```

---

## 🐛 Troubleshooting

### Connection Issues

**Problem**: "Connection refused" error

**Solutions**:
- ✅ Verify backend is running: `curl http://localhost:5000`
- ✅ Use your computer's IP, not `localhost`
- ✅ Check firewall allows port 5000
- ✅ Ensure device is on same Wi-Fi network

### Chat Not Working

**Problem**: Messages not appearing

**Solutions**:
- ✅ Check Socket.IO connection in logs
- ✅ Verify `socketUrl` is correct in config
- ✅ Ensure user is logged in
- ✅ Restart app to re-establish connection

### Firebase Errors

**Problem**: FCM token errors

**Solutions**:
- ✅ Expected on iOS simulator (no APNS)
- ✅ Errors are silently caught
- ✅ Notifications work on real devices
- ✅ Reconfigure Firebase if needed: `flutterfire configure`

### Build Issues

**Problem**: Build fails

**Solutions**:
```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter run
```

---

## 📂 Important Files

| File | Purpose |
|------|---------|
| `lib/config/env_config.dart` | Environment configuration |
| `lib/main.dart` | App entry point |
| `lib/constants/api_constants.dart` | API endpoints |
| `pubspec.yaml` | Dependencies |
| `android/app/build.gradle` | Android config |
| `ios/Runner/Info.plist` | iOS config |

---

## 🔐 Security

- ✅ Secure token storage with `flutter_secure_storage`
- ✅ Biometric authentication support
- ✅ HTTPS for production
- ✅ Input validation and sanitization
- ✅ JWT-based authentication

---

## 🚦 Status

| Feature | Status |
|---------|--------|
| Authentication | ✅ Complete |
| Gym Booking | ✅ Complete |
| Spa Booking | ✅ Complete |
| Childcare | ✅ Complete |
| E-commerce | ✅ Complete |
| Chat | ✅ Complete & Integrated |
| Payments | ✅ Complete |
| Loyalty | ✅ Complete |
| Vouchers | ✅ Complete |
| Referrals | ✅ Complete |

---

## 📝 Recent Updates

### ✨ Latest Changes

- ✅ **Chat Integration**: Fully integrated real-time chat
  - Chat button in home screen header
  - Unread message badges
  - Messages option in profile menu
  - Auto-initialization on login

- ✅ **Environment Configuration**:
  - New `env_config.dart` for centralized config
  - Auto-detection script for IP address
  - Support for environment variables

- ✅ **Navigation Improvements**:
  - Added `/chat` route
  - Chat accessible from home and profile
  - Proper provider wiring

- ✅ **Documentation**:
  - Comprehensive setup guide
  - Configuration script
  - Troubleshooting section

---

## 🤝 Support

For issues or questions:

1. Check the [Setup Guide](SETUP_GUIDE.md)
2. Review troubleshooting section
3. Check Flutter logs: `flutter logs`
4. Contact development team

---

## 📄 License

Proprietary - Women's Den ERP System

---

## 🎯 Quick Commands Reference

```bash
# Configuration
./configure.sh                    # Auto-configure

# Development
flutter run                       # Run app
flutter doctor                    # Check setup
flutter pub get                   # Install dependencies
flutter clean                     # Clean build

# Testing
flutter test                      # Run tests
flutter analyze                   # Analyze code

# Building
flutter build apk --release       # Android APK
flutter build appbundle --release # Android App Bundle
flutter build ios --release       # iOS build

# Debugging
flutter logs                      # View logs
flutter devices                   # List devices
```

---

**Made with ❤️ for Women's Den**

🚀 **Ready to get started?** Run `./configure.sh` and you're good to go!
