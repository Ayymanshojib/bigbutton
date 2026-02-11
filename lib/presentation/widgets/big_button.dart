import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/audio_service.dart';
import '../../core/themes/app_theme.dart';

/// Custom big button widget optimized for elderly users
class BigButton extends StatelessWidget {
  final VoidCallback onPressed;
  final IconData icon;
  final String label;
  final Color color;
  final double? iconSize;
  final double? fontSize;
  final double? buttonSize;
  final bool enabled;

  const BigButton({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.label,
    required this.color,
    this.iconSize,
    this.fontSize,
    this.buttonSize,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final actualButtonSize = buttonSize ?? AppConstants.bigButtonSize;
    final actualIconSize = iconSize ?? 32.0;
    final actualFontSize = fontSize ?? AppConstants.largeFontSize;

    return SizedBox(
      width: actualButtonSize,
      height: actualButtonSize,
      child: ElevatedButton(
        onPressed: enabled
            ? () async {
                // Play feedback before executing action
                await AudioService.playButtonClick();
                onPressed();
              }
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: enabled ? color : Colors.grey,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          elevation: enabled ? 6.0 : 2.0,
          padding: const EdgeInsets.all(16.0),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: actualIconSize,
                color: enabled ? Colors.white : Colors.grey[400],
              ),
              const SizedBox(height: 4.0),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: actualFontSize,
                  fontWeight: FontWeight.bold,
                  color: enabled ? Colors.white : Colors.grey[400],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Even bigger button for primary actions like dial pad numbers
class HugeButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String text;
  final Color color;
  final Color textColor;
  final double? fontSize;
  final double? buttonSize;
  final bool enabled;

  const HugeButton({
    super.key,
    required this.onPressed,
    required this.text,
    required this.color,
    this.textColor = Colors.white,
    this.fontSize,
    this.buttonSize,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final actualButtonSize = buttonSize ?? AppConstants.hugeButtonSize;
    final actualFontSize = fontSize ?? AppConstants.massiveFontSize;

    return SizedBox(
      width: actualButtonSize,
      height: actualButtonSize,
      child: ElevatedButton(
        onPressed: enabled
            ? () async {
                // Play feedback before executing action
                await AudioService.playButtonClick();
                onPressed();
              }
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: enabled ? color : Colors.grey,
          foregroundColor: textColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
          ),
          elevation: enabled ? 8.0 : 2.0,
          padding: const EdgeInsets.all(16.0),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: actualFontSize,
              fontWeight: FontWeight.bold,
              color: enabled ? textColor : Colors.grey[400],
            ),
          ),
        ),
      ),
    );
  }
}

/// Special button for dial pad with number and letters
class DialPadButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String number;
  final String letters;
  final double? buttonSize;
  final double? numberFontSize;
  final double? lettersFontSize;

  const DialPadButton({
    super.key,
    required this.onPressed,
    required this.number,
    required this.letters,
    this.buttonSize,
    this.numberFontSize,
    this.lettersFontSize,
  });

  @override
  Widget build(BuildContext context) {
    final actualButtonSize = buttonSize ?? AppConstants.hugeButtonSize;
    final actualNumberFontSize = numberFontSize ?? AppConstants.massiveFontSize;
    final actualLettersFontSize = lettersFontSize ?? 16.0;

    return SizedBox(
      width: actualButtonSize,
      height: actualButtonSize,
      child: ElevatedButton(
        onPressed: () async {
          // Play feedback and speak number
          await AudioService.playButtonClick();
          onPressed();
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.dialPadButtonColor,
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
            side: BorderSide(color: Colors.grey[300]!, width: 2.0),
          ),
          elevation: 4.0,
          padding: EdgeInsets.zero,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                number,
                style: TextStyle(
                  fontSize: actualNumberFontSize,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              if (letters.isNotEmpty) ...[
                const SizedBox(height: 2.0),
                Text(
                  letters,
                  style: TextStyle(
                    fontSize: actualLettersFontSize,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
