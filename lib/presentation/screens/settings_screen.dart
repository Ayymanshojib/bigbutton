import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/audio_service.dart';
import '../../presentation/providers/settings_provider.dart';

/// Settings Screen with user preferences
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _pinController = TextEditingController();

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(
            fontSize: AppConstants.largeFontSize,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.grey,
        elevation: 4,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 32.0),
          onPressed: () async {
            await AudioService.playButtonClick();
            Navigator.pop(context);
          },
        ),
      ),
      body: SafeArea(
        child: Consumer<SettingsProvider>(
          builder: (context, settingsProvider, child) {
            if (settingsProvider.isLoading) {
              return const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Font Size Settings
                  _buildSectionTitle('Font Size'),
                  _buildFontSizeSelector(settingsProvider),
                  const SizedBox(height: 24.0),

                  // Audio Settings
                  _buildSectionTitle('Audio & Vibration'),
                  _buildAudioSettings(settingsProvider),
                  const SizedBox(height: 24.0),

                  // Display Settings
                  _buildSectionTitle('Display'),
                  _buildDisplaySettings(settingsProvider),
                  const SizedBox(height: 24.0),

                  // Setup Mode
                  _buildSectionTitle('Setup Mode'),
                  _buildSetupMode(settingsProvider),
                  const SizedBox(height: 24.0),

                  // About
                  _buildSectionTitle('About'),
                  _buildAboutSection(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// Build section title
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 24.0,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
    );
  }

  /// Build font size selector
  Widget _buildFontSizeSelector(SettingsProvider settingsProvider) {
    return Card(
      elevation: 4.0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Text Size: ${_getFontSizeLabel(settingsProvider.settings.fontSize)}',
              style: const TextStyle(
                fontSize: 20.0,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildFontSizeButton('Normal', 1.0, settingsProvider),
                _buildFontSizeButton('Large', 1.5, settingsProvider),
                _buildFontSizeButton('Extra Large', 2.0, settingsProvider),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Build font size button
  Widget _buildFontSizeButton(
    String label,
    double size,
    SettingsProvider settingsProvider,
  ) {
    final isSelected = settingsProvider.settings.fontSize == size;

    return ElevatedButton(
      onPressed: () async {
        await AudioService.playButtonClick();
        await settingsProvider.updateFontSize(size);
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? Colors.blue : Colors.grey[300],
        foregroundColor: isSelected ? Colors.white : Colors.black,
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
      ),
    );
  }

  /// Build audio settings
  Widget _buildAudioSettings(SettingsProvider settingsProvider) {
    return Card(
      elevation: 4.0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildSwitchTile(
              'Button Sounds',
              'Play sound when pressing buttons',
              settingsProvider.settings.soundEnabled,
              (value) => settingsProvider.toggleSound(),
            ),
            const Divider(),
            _buildSwitchTile(
              'Vibration',
              'Vibrate when pressing buttons',
              settingsProvider.settings.vibrationEnabled,
              (value) => settingsProvider.toggleVibration(),
            ),
            const Divider(),
            _buildSwitchTile(
              'Speak Numbers',
              'Speak numbers aloud when dialing',
              settingsProvider.settings.speakNumbersEnabled,
              (value) => settingsProvider.toggleSpeakNumbers(),
            ),
          ],
        ),
      ),
    );
  }

  /// Build display settings
  Widget _buildDisplaySettings(SettingsProvider settingsProvider) {
    return Card(
      elevation: 4.0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildSwitchTile(
              'High Contrast',
              'Increase contrast for better visibility',
              settingsProvider.settings.highContrastMode,
              (value) => settingsProvider.toggleHighContrast(),
            ),
            const Divider(),
            ListTile(
              title: const Text(
                'Language',
                style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                _getLanguageLabel(settingsProvider.settings.language),
                style: const TextStyle(fontSize: 16.0),
              ),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                // TODO: Implement language selection
                _showLanguageDialog(settingsProvider);
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Build setup mode section
  Widget _buildSetupMode(SettingsProvider settingsProvider) {
    return Card(
      elevation: 4.0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Child Setup Mode',
                  style: const TextStyle(
                    fontSize: 18.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  settingsProvider.isSetupModeEnabled ? 'Enabled' : 'Disabled',
                  style: TextStyle(
                    fontSize: 16.0,
                    color: settingsProvider.isSetupModeEnabled
                        ? Colors.green
                        : Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8.0),
            const Text(
              'Protect settings with a PIN code',
              style: TextStyle(fontSize: 14.0, color: Colors.grey),
            ),
            const SizedBox(height: 16.0),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      await AudioService.playButtonClick();
                      _showPinSetupDialog(settingsProvider, isSetup: true);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text(
                      'Set PIN',
                      style: TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                if (settingsProvider.isSetupModeEnabled) ...[
                  const SizedBox(width: 8.0),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        await AudioService.playButtonClick();
                        _showPinSetupDialog(settingsProvider, isSetup: false);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text(
                        'Remove PIN',
                        style: TextStyle(
                          fontSize: 16.0,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Build about section
  Widget _buildAboutSection() {
    return Card(
      elevation: 4.0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              AppConstants.appName,
              style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8.0),
            Text(
              'Version ${AppConstants.appVersion}',
              style: const TextStyle(fontSize: 16.0, color: Colors.grey),
            ),
            const SizedBox(height: 12.0),
            Text(
              'Powered by Ayynova',
              style: const TextStyle(fontSize: 16.0, color: Colors.grey),
            ),
            Text(
              'Developed by Ayyman Shojib',
              style: const TextStyle(fontSize: 16.0, color: Colors.grey),
            ),
            const SizedBox(height: 16.0),
            const Text(
              'A simple phone dialer designed for elderly users with large buttons and high contrast colors.',
              style: TextStyle(fontSize: 16.0),
            ),
            const SizedBox(height: 16.0),
            ElevatedButton(
              onPressed: () async {
                await AudioService.playButtonClick();
                _showResetDialog();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
              ),
              child: const Text(
                'Reset to Defaults',
                style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build switch tile
  Widget _buildSwitchTile(
    String title,
    String subtitle,
    bool value,
    Function(bool) onChanged,
  ) {
    return SwitchListTile(
      title: Text(
        title,
        style: const TextStyle(fontSize: 18.0, fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 14.0, color: Colors.grey),
      ),
      value: value,
      onChanged: (newValue) async {
        await AudioService.playButtonClick();
        onChanged(newValue);
      },
      activeThumbColor: Colors.blue,
    );
  }

  /// Show PIN setup dialog
  void _showPinSetupDialog(
    SettingsProvider settingsProvider, {
    required bool isSetup,
  }) {
    final pinController = TextEditingController();
    final confirmController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          isSetup ? 'Set Setup PIN' : 'Remove Setup PIN',
          style: const TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold),
        ),
        content: isSetup
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: pinController,
                    decoration: const InputDecoration(
                      labelText: 'Enter PIN',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    obscureText: true,
                    style: const TextStyle(fontSize: 18.0),
                  ),
                  const SizedBox(height: 16.0),
                  TextField(
                    controller: confirmController,
                    decoration: const InputDecoration(
                      labelText: 'Confirm PIN',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    obscureText: true,
                    style: const TextStyle(fontSize: 18.0),
                  ),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Enter current PIN to remove setup mode',
                    style: TextStyle(fontSize: 16.0),
                  ),
                  const SizedBox(height: 16.0),
                  TextField(
                    controller: pinController,
                    decoration: const InputDecoration(
                      labelText: 'Current PIN',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    obscureText: true,
                    style: const TextStyle(fontSize: 18.0),
                  ),
                ],
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(fontSize: 18.0)),
          ),
          ElevatedButton(
            onPressed: () async {
              if (isSetup) {
                if (pinController.text == confirmController.text &&
                    pinController.text.length == 4) {
                  await settingsProvider.setPin(pinController.text);
                  if (mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text(
                          'PIN set successfully',
                          style: TextStyle(fontSize: 18.0),
                        ),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } else {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'PINs do not match or invalid',
                          style: TextStyle(fontSize: 18.0),
                        ),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              } else {
                if (settingsProvider.verifyPin(pinController.text)) {
                  await settingsProvider.removePin();
                  if (mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text(
                          'PIN removed successfully',
                          style: TextStyle(fontSize: 18.0),
                        ),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } else {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Incorrect PIN',
                          style: TextStyle(fontSize: 18.0),
                        ),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              }
            },
            child: Text(
              isSetup ? 'Set' : 'Remove',
              style: const TextStyle(fontSize: 18.0),
            ),
          ),
        ],
      ),
    );
  }

  /// Show language dialog
  void _showLanguageDialog(SettingsProvider settingsProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Select Language',
          style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildLanguageOption('English', 'en-US', settingsProvider),
            _buildLanguageOption('Spanish', 'es-ES', settingsProvider),
            _buildLanguageOption('French', 'fr-FR', settingsProvider),
            _buildLanguageOption('German', 'de-DE', settingsProvider),
          ],
        ),
      ),
    );
  }

  /// Build language option
  Widget _buildLanguageOption(
    String name,
    String code,
    SettingsProvider settingsProvider,
  ) {
    final isSelected = settingsProvider.settings.language == code;

    return ListTile(
      title: Text(name, style: const TextStyle(fontSize: 18.0)),
      trailing: isSelected ? const Icon(Icons.check, color: Colors.blue) : null,
      onTap: () async {
        await AudioService.playButtonClick();
        await settingsProvider.updateLanguage(code);
        Navigator.pop(context);
      },
    );
  }

  /// Show reset dialog
  void _showResetDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Reset Settings',
          style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Are you sure you want to reset all settings to default values? This action cannot be undone.',
          style: TextStyle(fontSize: 18.0),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(fontSize: 18.0)),
          ),
          ElevatedButton(
            onPressed: () async {
              await AudioService.playButtonClick();
              final settings = Provider.of<SettingsProvider>(
                context,
                listen: false,
              );
              await settings.resetToDefaults();
              if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text(
                      'Settings reset to defaults',
                      style: TextStyle(fontSize: 18.0),
                    ),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Reset', style: TextStyle(fontSize: 18.0)),
          ),
        ],
      ),
    );
  }

  /// Get font size label
  String _getFontSizeLabel(double size) {
    switch (size) {
      case 1.0:
        return 'Normal';
      case 1.5:
        return 'Large';
      case 2.0:
        return 'Extra Large';
      default:
        return 'Custom';
    }
  }

  /// Get language label
  String _getLanguageLabel(String language) {
    switch (language) {
      case 'en-US':
        return 'English';
      case 'es-ES':
        return 'Spanish';
      case 'fr-FR':
        return 'French';
      case 'de-DE':
        return 'German';
      default:
        return 'English';
    }
  }
}
