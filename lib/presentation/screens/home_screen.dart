import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/themes/app_theme.dart';
import '../../core/services/audio_service.dart';
import '../widgets/big_button.dart';
import 'dial_screen.dart';
import 'speed_dial_screen.dart';
import 'sos_screen.dart';
import 'call_history_screen.dart';
import 'settings_screen.dart';

/// Home Screen with main navigation buttons
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/dillerlogo.png',
              height: 32.0,
              width: 32.0,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 12.0),
            Text(
              AppConstants.appName,
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        backgroundColor: AppTheme.callButtonColor,
        elevation: 4,
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Main navigation buttons in 2x3 grid
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16.0,
                  mainAxisSpacing: 16.0,
                  children: [
                    // Dial Button
                    BigButton(
                      onPressed: () => _navigateToDial(context),
                      icon: Icons.dialpad,
                      label: 'Dial',
                      color: AppTheme.callButtonColor,
                      iconSize: 48.0,
                    ),

                    // Speed Dial Button
                    BigButton(
                      onPressed: () => _navigateToSpeedDial(context),
                      icon: Icons.star,
                      label: 'Speed\nDial',
                      color: AppTheme.callButtonColor,
                      iconSize: 48.0,
                    ),

                    // SOS Button
                    BigButton(
                      onPressed: () => _navigateToSos(context),
                      icon: Icons.emergency,
                      label: 'SOS',
                      color: AppTheme.sosButtonColor,
                      iconSize: 48.0,
                    ),

                    // Call History Button
                    BigButton(
                      onPressed: () => _navigateToCallHistory(context),
                      icon: Icons.history,
                      label: 'Call\nHistory',
                      color: Colors.blue,
                      iconSize: 48.0,
                    ),

                    // Settings Button
                    BigButton(
                      onPressed: () => _navigateToSettings(context),
                      icon: Icons.settings,
                      label: 'Settings',
                      color: Colors.grey,
                      iconSize: 48.0,
                    ),

                    // Empty space for future features
                    const SizedBox.shrink(),
                  ],
                ),
              ),

              const SizedBox(height: 12.0),

              // Bottom info text
              Padding(
                padding: const EdgeInsets.only(bottom: 4.0),
                child: Text(
                  'EasyDial - Simple Phone for Everyone',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                    fontSize: 18.0,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Navigation methods with feedback
  void _navigateToDial(BuildContext context) async {
    await AudioService.playButtonClick();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const DialScreen()),
    );
  }

  void _navigateToSpeedDial(BuildContext context) async {
    await AudioService.playButtonClick();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SpeedDialScreen()),
    );
  }

  void _navigateToSos(BuildContext context) async {
    await AudioService.playButtonClick();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SosScreen()),
    );
  }

  void _navigateToCallHistory(BuildContext context) async {
    await AudioService.playButtonClick();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CallHistoryScreen()),
    );
  }

  void _navigateToSettings(BuildContext context) async {
    await AudioService.playButtonClick();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SettingsScreen()),
    );
  }
}
