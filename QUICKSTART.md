# 🚀 Women's Den Mobile App - Quick Start Guide

## ✨ What You Have

A fully functional Flutter mobile application for Women's Den with:

### Features Implemented
- ✅ User Authentication (Login/Register)
- ✅ Home Dashboard with Membership Card
- ✅ Service Cards (Gym, Spa, Childcare, Shop)
- ✅ Bookings Management
- ✅ Shopping Experience
- ✅ User Profile
- ✅ Bottom Navigation
- ✅ Beautiful UI matching PWA design

### Color Scheme
All screens use the Women's Den brand colors:
- Primary: Teal (#23839B)
- Gold Accent (#EBBF9A)
- Service colors (Purple, Pink, Teal, Orange)

## 🏃 Running the App

### Option 1: Quick Run
```bash
cd mobile-app
flutter pub get
flutter run
```

### Option 2: With Hot Reload (Recommended for Development)
```bash
cd mobile-app
flutter pub get
flutter run
# Press 'r' to hot reload
# Press 'R' to hot restart
```

## 📱 What You'll See

1. **Splash Screen** → Shows Women's Den logo while checking auth
2. **Login Screen** → Beautiful auth screen with email/password
3. **Home Dashboard** → Personalized greeting, membership card, service cards
4. **Bottom Navigation** → Home, Bookings, Shop, Profile

## 🔧 Configuration

Before running, update the API endpoint in:
`lib/constants/api_constants.dart`

```dart
static const String baseUrl = 'YOUR_API_URL';
```

Default: `http://localhost:5000/api/v1`

## 📦 Project Structure

```
mobile-app/
├── lib/
│   ├── config/          # Theme & app configuration
│   ├── constants/       # API endpoints & constants
│   ├── models/          # Data models (User, Product, Booking)
│   ├── services/        # API & Auth services
│   ├── providers/       # State management
│   ├── screens/         # All app screens
│   │   ├── auth/
│   │   ├── home/
│   │   ├── bookings/
│   │   ├── shop/
│   │   └── profile/
│   ├── widgets/         # Reusable components
│   └── main.dart        # App entry point
├── assets/              # Images and icons
└── pubspec.yaml         # Dependencies
```

## 🎨 Screens Created (22 Dart files)

### Core
- `main.dart` - App entry & auth checker
- `main_screen.dart` - Bottom navigation wrapper

### Authentication
- `login_screen.dart` - Login form
- `register_screen.dart` - Registration form

### Main Screens
- `home_screen.dart` - Dashboard with service cards
- `bookings_screen.dart` - All bookings with filters
- `shop_screen.dart` - Product catalog
- `profile_screen.dart` - User profile & settings

### Widgets
- `custom_button.dart` - Styled buttons
- `custom_text_field.dart` - Form inputs
- `service_card.dart` - Service category cards
- `product_card.dart` - Product display cards
- `booking_card.dart` - Booking items

## 🧪 Testing

The app currently uses mock data for demonstration. To connect to real API:
1. Ensure backend is running
2. Update API endpoint
3. Test authentication flow

## 📱 Device Testing

### Android Emulator
```bash
flutter emulators
flutter emulators --launch <emulator_id>
flutter run
```

### iOS Simulator (Mac only)
```bash
open -a Simulator
flutter run
```

### Physical Device
1. Enable USB debugging (Android) or trust computer (iOS)
2. Connect device
3. Run `flutter devices` to verify
4. Run `flutter run`

## 🎯 Next Steps

1. **Run the app**: `flutter run`
2. **Test features**: Login, browse services, view bookings
3. **Customize**: Add real data, connect to API
4. **Extend**: Add more features as needed

## 💡 Pro Tips

- Hot reload (`r`) - Fast updates without losing state
- Hot restart (`R`) - Full app restart
- Flutter DevTools - Debug and inspect widgets
- Use VSCode/Android Studio Flutter extensions

## 🐛 Common Issues

**Issue**: Gradle errors on Android
**Fix**: Update Gradle wrapper as suggested

**Issue**: Dependencies not found
**Fix**: Run `flutter pub get`

**Issue**: API connection fails
**Fix**: Check API endpoint and ensure backend is running

## 🎨 Customization

All colors are centralized in `lib/config/app_theme.dart`
Update `AppColors` class to change the theme.

---

**Ready to go!** Run `flutter run` and enjoy your stunning Women's Den mobile app! 🎉
