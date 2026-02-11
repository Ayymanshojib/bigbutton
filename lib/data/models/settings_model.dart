/// App settings model for user preferences
class SettingsModel {
  final double fontSize;
  final bool soundEnabled;
  final bool vibrationEnabled;
  final bool speakNumbersEnabled;
  final String language;
  final bool highContrastMode;
  final String? setupPin; // PIN for child setup mode
  
  const SettingsModel({
    this.fontSize = 1.0, // 1.0 = normal, 1.5 = large, 2.0 = extra large
    this.soundEnabled = true,
    this.vibrationEnabled = true,
    this.speakNumbersEnabled = true,
    this.language = 'en-US',
    this.highContrastMode = false,
    this.setupPin,
  });
  
  /// Create settings from JSON
  factory SettingsModel.fromJson(Map<String, dynamic> json) {
    return SettingsModel(
      fontSize: (json['fontSize'] as num?)?.toDouble() ?? 1.0,
      soundEnabled: json['soundEnabled'] as bool? ?? true,
      vibrationEnabled: json['vibrationEnabled'] as bool? ?? true,
      speakNumbersEnabled: json['speakNumbersEnabled'] as bool? ?? true,
      language: json['language'] as String? ?? 'en-US',
      highContrastMode: json['highContrastMode'] as bool? ?? false,
      setupPin: json['setupPin'] as String?,
    );
  }
  
  /// Convert settings to JSON
  Map<String, dynamic> toJson() {
    return {
      'fontSize': fontSize,
      'soundEnabled': soundEnabled,
      'vibrationEnabled': vibrationEnabled,
      'speakNumbersEnabled': speakNumbersEnabled,
      'language': language,
      'highContrastMode': highContrastMode,
      'setupPin': setupPin,
    };
  }
  
  /// Create a copy with updated values
  SettingsModel copyWith({
    double? fontSize,
    bool? soundEnabled,
    bool? vibrationEnabled,
    bool? speakNumbersEnabled,
    String? language,
    bool? highContrastMode,
    String? setupPin,
    String? setupPinRemoved, // Use null to remove PIN
  }) {
    return SettingsModel(
      fontSize: fontSize ?? this.fontSize,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      speakNumbersEnabled: speakNumbersEnabled ?? this.speakNumbersEnabled,
      language: language ?? this.language,
      highContrastMode: highContrastMode ?? this.highContrastMode,
      setupPin: setupPinRemoved != null ? null : (setupPin ?? this.setupPin),
    );
  }
  
  /// Get actual font size based on multiplier
  double get actualFontSize => fontSize;
  
  /// Check if setup mode is enabled (has PIN)
  bool get isSetupModeEnabled => setupPin != null && setupPin!.isNotEmpty;
  
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SettingsModel &&
        other.fontSize == fontSize &&
        other.soundEnabled == soundEnabled &&
        other.vibrationEnabled == vibrationEnabled &&
        other.speakNumbersEnabled == speakNumbersEnabled &&
        other.language == language &&
        other.highContrastMode == highContrastMode &&
        other.setupPin == setupPin;
  }
  
  @override
  int get hashCode {
    return Object.hash(
      fontSize,
      soundEnabled,
      vibrationEnabled,
      speakNumbersEnabled,
      language,
      highContrastMode,
      setupPin,
    );
  }
  
  @override
  String toString() {
    return 'SettingsModel(fontSize: $fontSize, soundEnabled: $soundEnabled, vibrationEnabled: $vibrationEnabled, speakNumbersEnabled: $speakNumbersEnabled, language: $language, highContrastMode: $highContrastMode, hasPin: ${setupPin != null})';
  }
}
