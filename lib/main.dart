import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/themes/app_theme.dart';
import 'core/services/audio_service.dart';
import 'core/services/phone_service.dart';
import 'data/repositories/storage_repository.dart';
import 'presentation/providers/settings_provider.dart';
import 'presentation/screens/home_screen.dart';

void main() async {
  // Ensure Flutter bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize services
  await _initializeServices();

  runApp(const EasyDialApp());
}

/// Initialize all required services
Future<void> _initializeServices() async {
  try {
    // Initialize storage
    await StorageRepository.initialize();

    // Initialize audio service
    await AudioService.initialize();

    // Initialize phone service and request permissions
    await PhoneService.initialize();

    print('EasyDial services initialized successfully');
  } catch (e) {
    print('Error initializing services: $e');
  }
}

/// Main app widget
class EasyDialApp extends StatelessWidget {
  const EasyDialApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => SettingsProvider()..initialize(),
      child: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, child) {
          AudioService.updateSettings(
            soundEnabled: settingsProvider.settings.soundEnabled,
            vibrationEnabled: settingsProvider.settings.vibrationEnabled,
            speakNumbersEnabled: settingsProvider.settings.speakNumbersEnabled,
            language: settingsProvider.settings.language,
          );

          return MaterialApp(
            title: 'EasyDial',
            debugShowCheckedModeBanner: false,
            theme: settingsProvider.settings.highContrastMode
                ? AppTheme.highContrastTheme
                : AppTheme.lightTheme,
            home: const HomeScreen(),
            // Disable the debug banner for cleaner UI
            builder: (context, child) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(
                    settingsProvider.settings.fontSize,
                  ),
                ),
                child: child!,
              );
            },
          );
        },
      ),
    );
  }
}
