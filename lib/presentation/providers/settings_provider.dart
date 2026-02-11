import 'package:flutter/foundation.dart';
import '../../data/models/settings_model.dart';
import '../../data/repositories/storage_repository.dart';

/// Provider for managing app settings state
class SettingsProvider with ChangeNotifier {
  SettingsModel _settings = const SettingsModel();
  bool _isLoading = false;
  String? _error;
  
  // Getters
  SettingsModel get settings => _settings;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  /// Initialize settings from storage
  Future<void> initialize() async {
    _setLoading(true);
    try {
      _settings = await StorageRepository.getSettings();
      _error = null;
    } catch (e) {
      _error = 'Failed to load settings: $e';
    } finally {
      _setLoading(false);
    }
  }
  
  /// Update font size
  Future<void> updateFontSize(double fontSize) async {
    if (_settings.fontSize == fontSize) return;
    
    _settings = _settings.copyWith(fontSize: fontSize);
    await _saveSettings();
  }
  
  /// Toggle sound enabled
  Future<void> toggleSound() async {
    _settings = _settings.copyWith(soundEnabled: !_settings.soundEnabled);
    await _saveSettings();
  }
  
  /// Toggle vibration enabled
  Future<void> toggleVibration() async {
    _settings = _settings.copyWith(vibrationEnabled: !_settings.vibrationEnabled);
    await _saveSettings();
  }
  
  /// Toggle speak numbers enabled
  Future<void> toggleSpeakNumbers() async {
    _settings = _settings.copyWith(speakNumbersEnabled: !_settings.speakNumbersEnabled);
    await _saveSettings();
  }
  
  /// Update language
  Future<void> updateLanguage(String language) async {
    if (_settings.language == language) return;
    
    _settings = _settings.copyWith(language: language);
    await _saveSettings();
  }
  
  /// Toggle high contrast mode
  Future<void> toggleHighContrast() async {
    _settings = _settings.copyWith(highContrastMode: !_settings.highContrastMode);
    await _saveSettings();
  }
  
  /// Set setup PIN
  Future<void> setPin(String pin) async {
    _settings = _settings.copyWith(setupPin: pin);
    await _saveSettings();
  }
  
  /// Remove setup PIN
  Future<void> removePin() async {
    _settings = _settings.copyWith(setupPinRemoved: '');
    await _saveSettings();
  }
  
  /// Verify PIN
  bool verifyPin(String pin) {
    return _settings.setupPin == pin;
  }
  
  /// Check if setup mode is enabled
  bool get isSetupModeEnabled => _settings.isSetupModeEnabled;
  
  /// Get scaled font size based on settings
  double getScaledFontSize(double baseSize) {
    return baseSize * _settings.fontSize;
  }
  
  /// Private method to save settings
  Future<void> _saveSettings() async {
    _setLoading(true);
    try {
      await StorageRepository.saveSettings(_settings);
      _error = null;
    } catch (e) {
      _error = 'Failed to save settings: $e';
    } finally {
      _setLoading(false);
    }
  }
  
  /// Private method to set loading state
  void _setLoading(bool loading) {
    if (_isLoading != loading) {
      _isLoading = loading;
      notifyListeners();
    }
  }
  
  /// Clear error
  void clearError() {
    if (_error != null) {
      _error = null;
      notifyListeners();
    }
  }
  
  /// Reset to default settings
  Future<void> resetToDefaults() async {
    _settings = const SettingsModel();
    await _saveSettings();
  }
}
