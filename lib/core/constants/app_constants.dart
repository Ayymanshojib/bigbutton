/// App-wide constants for EasyDial
class AppConstants {
  // App information
  static const String appName = 'EasyDial';
  static const String appVersion = '1.0.0';
  
  // UI Constants
  static const double bigButtonSize = 80.0;
  static const double hugeButtonSize = 120.0;
  static const double largeFontSize = 32.0;
  static const double hugeFontSize = 48.0;
  static const double massiveFontSize = 64.0;
  
  // Colors - High contrast for elderly users
  static const int primaryColorValue = 0xFF2196F3; // Blue
  static const int secondaryColorValue = 0xFF4CAF50; // Green
  static const int dangerColorValue = 0xFFF44336; // Red
  static const int backgroundColorValue = 0xFFFFFFFF; // White
  static const int textColorValue = 0xFF000000; // Black
  
  // SOS settings
  static const int sosLongPressDuration = 3; // seconds
  static const int maxSosContacts = 5;
  
  // Storage keys
  static const String settingsKey = 'app_settings';
  static const String speedDialKey = 'speed_dial_contacts';
  static const String sosContactsKey = 'sos_contacts';
  static const String callHistoryKey = 'call_history';
  static const String pinKey = 'setup_pin';
  
  // Audio settings
  static const String buttonClickSound = 'button_click.mp3';
  static const double defaultVolume = 0.8;
  
  // Vibration settings
  static const Duration shortVibration = Duration(milliseconds: 100);
  static const Duration longVibration = Duration(milliseconds: 500);
}
