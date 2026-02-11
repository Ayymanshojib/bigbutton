# EasyDial – Big Button Dialer

A simple, accessible phone dialer app designed specifically for elderly users with poor eyesight and shaky hands.

## 🎯 App Goal

Create an extremely simple phone dialer that prioritizes accessibility and ease of use over complex features. The app focuses on safe, mistake-free calling for elderly people.

## ✨ Key Features

### 🏠 Home Screen
- **Big Button Navigation**: 2x3 grid with large touch targets
- **High Contrast Colors**: Easy-to-see buttons with clear labels
- **Simple Layout**: Only 5 main options - Dial, Speed Dial, SOS, Call History, Settings

### 📞 Dial Screen
- **3x4 Numeric Pad**: Traditional phone layout with extra-large buttons
- **Visual Feedback**: Button press animations and sounds
- **Text-to-Speech**: Numbers spoken aloud when pressed (configurable)
- **Smart Display**: Shows formatted phone numbers as you type

### ⭐ Speed Dial
- **Photo-Based Contacts**: Visual contact cards with photos or initials
- **One-Tap Calling**: Instantly call favorite contacts
- **Easy Management**: Add/remove contacts with simple interface

### 🚨 SOS Emergency
- **Long Press Activation**: 3-second hold prevents accidental calls
- **Multiple Contacts**: Calls up to 5 emergency contacts sequentially
- **Visual Countdown**: Clear feedback during activation
- **Emergency Vibration**: Strong haptic feedback

### 📞 Call History
- **Recent Calls**: View incoming, outgoing, and missed calls
- **Quick Redial**: Tap any number to call again
- **Call Details**: See time, duration, and contact information

### ⚙️ Settings
- **Font Size**: Normal, Large, or Extra Large text
- **Audio Controls**: Toggle sounds, vibration, and text-to-speech
- **High Contrast Mode**: Enhanced visibility option
- **Language Support**: Multiple language options
- **Child Setup Mode**: PIN-protected settings for caregivers

## 🏗️ Technical Architecture

### Clean Architecture Structure
```
lib/
├── core/
│   ├── constants/          # App-wide constants
│   ├── services/           # Audio, phone, TTS services
│   └── themes/             # App themes and styling
├── data/
│   ├── models/             # Data models (Contact, Settings, etc.)
│   └── repositories/       # Local storage management
├── presentation/
│   ├── providers/          # State management
│   ├── screens/            # UI screens
│   └── widgets/            # Reusable UI components
└── main.dart               # App entry point
```

### Key Technologies
- **Flutter**: Latest stable version
- **Provider**: State management
- **SharedPreferences**: Local data storage
- **URL Launcher**: Phone call functionality
- **Audio Players**: Button click sounds
- **Flutter TTS**: Text-to-speech
- **Vibration**: Haptic feedback
- **Permission Handler**: Runtime permissions

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (latest stable)
- Android Studio or VS Code
- Android device/emulator for testing

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd easydial
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

### Android Setup

1. **Permissions**: The app requires these permissions (automatically requested):
   - `CALL_PHONE`: Make phone calls
   - `READ_CONTACTS`: Access contacts
   - `VIBRATE`: Haptic feedback

2. **Build for release**:
   ```bash
   flutter build apk --release
   ```

## 📱 Usage Guide

### For Elderly Users
1. **Making Calls**: 
   - Tap "Dial" → Enter number → Tap green "CALL" button
   - Or use "Speed Dial" for one-tap calling

2. **Emergency**:
   - Tap "SOS" → Hold red button for 3 seconds
   - App will call all emergency contacts

3. **Adjusting Settings**:
   - Tap "Settings" → Choose font size, sounds, etc.
   - Set PIN for child setup mode if needed

### For Caregivers
1. **Setup Speed Dial**:
   - Go to Speed Dial → Tap "+" → Add contact name and number

2. **Configure SOS**:
   - Go to SOS → Tap edit → Add emergency contacts
   - Test with short calls first

3. **Child Setup Mode**:
   - In Settings → Set PIN to prevent accidental changes
   - Enter PIN to modify settings later

## 🎨 Design Principles

### Accessibility First
- **Large Touch Targets**: Minimum 80x80px buttons
- **High Contrast**: Black text on white backgrounds
- **Bold Typography**: Clear, readable fonts
- **Minimal Gestures**: Only tap and long press
- **Error Prevention**: Confirmation dialogs for destructive actions

### Simplicity Over Features
- **Single Purpose**: Each screen does one thing well
- **Clear Navigation**: Always know where you are
- **Immediate Feedback**: Sound, vibration, and visual responses
- **Forgiving Interface**: Easy to undo mistakes

## 🔧 Customization

### Adding New Features

1. **New Screen**: Add to `presentation/screens/`
2. **New Service**: Add to `core/services/`
3. **New Data Model**: Add to `data/models/`

### Modifying UI

1. **Colors**: Update `core/themes/app_theme.dart`
2. **Sizes**: Update `core/constants/app_constants.dart`
3. **Components**: Modify widgets in `presentation/widgets/`

### Localization

1. **Add Language**: Update `SettingsScreen` language options
2. **Text Strings**: Extract to separate localization files
3. **TTS Language**: Update `AudioService` initialization

## 🧪 Testing

### Manual Testing Checklist
- [ ] All buttons respond to touch
- [ ] Phone calls work correctly
- [ ] SOS countdown functions properly
- [ ] Settings persist after restart
- [ ] Text-to-speech works when enabled
- [ ] Vibration feedback works
- [ ] Call history updates correctly

### Automated Testing
```bash
flutter test
```

## 📦 Building for Release

### Android Release Build
```bash
# Clean build
flutter clean
flutter pub get

# Build APK
flutter build apk --release

# Build App Bundle (recommended for Play Store)
flutter build appbundle --release
```

### Release Checklist
- [ ] Test on multiple Android versions
- [ ] Verify permissions work correctly
- [ ] Test with different screen sizes
- [ ] Check accessibility features
- [ ] Validate emergency functionality

## 🤝 Contributing

### Development Guidelines
1. **Keep it Simple**: Always prioritize elderly users
2. **Test Thoroughly**: Every feature must work reliably
3. **Document Changes**: Update this README for new features
4. **Follow Existing Patterns**: Use the established architecture

### Code Style
- Follow Flutter/Dart conventions
- Add comments for complex logic
- Use meaningful variable names
- Keep functions small and focused

## 📄 License

This project is designed to help elderly users stay connected with their loved ones. Please use it responsibly and contribute to making it more accessible.

## 🆘 Support

If you encounter issues or have suggestions:
1. Check the troubleshooting section above
2. Test on a physical Android device
3. Ensure all permissions are granted
4. Verify Flutter and Android dependencies are up to date

---

**Remember**: This app is designed for elderly users who may have limited technical knowledge. Always prioritize simplicity, accessibility, and reliability over complex features.
