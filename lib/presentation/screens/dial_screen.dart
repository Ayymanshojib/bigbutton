import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/themes/app_theme.dart';
import '../../core/services/audio_service.dart';
import '../../core/services/phone_service.dart';
import '../../data/models/call_history_model.dart';
import '../../data/repositories/storage_repository.dart';
import '../../presentation/providers/settings_provider.dart';
import '../widgets/big_button.dart';

/// Dial Screen with 3x4 numeric pad
class DialScreen extends StatefulWidget {
  const DialScreen({super.key});

  @override
  State<DialScreen> createState() => _DialScreenState();
}

class _DialScreenState extends State<DialScreen> {
  String _phoneNumber = '';
  bool _isCalling = false;

  // Dial pad configuration
  static const List<Map<String, String>> dialPadData = [
    {'number': '1', 'letters': ''},
    {'number': '2', 'letters': 'ABC'},
    {'number': '3', 'letters': 'DEF'},
    {'number': '4', 'letters': 'GHI'},
    {'number': '5', 'letters': 'JKL'},
    {'number': '6', 'letters': 'MNO'},
    {'number': '7', 'letters': 'PQRS'},
    {'number': '8', 'letters': 'TUV'},
    {'number': '9', 'letters': 'WXYZ'},
    {'number': '*', 'letters': ''},
    {'number': '0', 'letters': '+'},
    {'number': '#', 'letters': ''},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Dial',
          style: TextStyle(
            fontSize: AppConstants.largeFontSize,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppTheme.callButtonColor,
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
        child: Column(
          children: [
            // Phone number display
            Container(
              padding: const EdgeInsets.all(20.0),
              margin: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                children: [
                  Text(
                    _phoneNumber.isEmpty
                        ? 'Enter Number'
                        : PhoneService.formatPhoneNumber(_phoneNumber),
                    style: TextStyle(
                      fontSize: AppConstants.hugeFontSize,
                      fontWeight: FontWeight.bold,
                      color: _phoneNumber.isEmpty
                          ? Colors.grey[500]
                          : Colors.black,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (_phoneNumber.isNotEmpty) ...[
                    const SizedBox(height: 8.0),
                    Text(
                      '${_phoneNumber.length} digits',
                      style: TextStyle(fontSize: 18.0, color: Colors.grey[600]),
                    ),
                  ],
                ],
              ),
            ),

            // Dial pad
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final double availableHeight = constraints.maxHeight;
                    const int rows = 4;
                    final double rowHeight =
                        (availableHeight - (3 * 16.0)) / rows;
                    final double clampedRowHeight = rowHeight.clamp(
                      80.0,
                      140.0,
                    );

                    return GridView.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 16.0,
                        mainAxisSpacing: 16.0,
                        childAspectRatio: 1.2,
                        mainAxisExtent: clampedRowHeight,
                      ),
                      itemCount: dialPadData.length,
                      itemBuilder: (context, index) {
                        final data = dialPadData[index];
                        return DialPadButton(
                          onPressed: () => _onNumberPressed(data['number']!),
                          number: data['number']!,
                          letters: data['letters']!,
                          buttonSize: clampedRowHeight,
                        );
                      },
                    );
                  },
                ),
              ),
            ),

            // Call and End buttons
            Container(
              padding: const EdgeInsets.all(16.0),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final int count = _isCalling ? 3 : 2;
                  const double spacing = 12.0;
                  final double buttonSize =
                      (constraints.maxWidth - (spacing * (count - 1))) / count;
                  final double clampedButtonSize = buttonSize
                      .clamp(72.0, 110.0)
                      .toDouble();

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Call button
                      HugeButton(
                        onPressed: _isCalling || _phoneNumber.isEmpty
                            ? () {}
                            : _makeCall,
                        text: 'CALL',
                        color: AppTheme.callButtonColor,
                        buttonSize: clampedButtonSize,
                        enabled: !_isCalling && _phoneNumber.isNotEmpty,
                      ),

                      const SizedBox(width: spacing),

                      // Delete button
                      HugeButton(
                        onPressed: _phoneNumber.isEmpty
                            ? () {}
                            : _deleteLastDigit,
                        text: 'DEL',
                        color: Colors.orange,
                        buttonSize: clampedButtonSize,
                        enabled: _phoneNumber.isNotEmpty,
                      ),

                      // End call button (shown only when calling)
                      if (_isCalling) ...[
                        const SizedBox(width: spacing),
                        HugeButton(
                          onPressed: _endCall,
                          text: 'END',
                          color: AppTheme.endCallButtonColor,
                          buttonSize: clampedButtonSize,
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        color: Colors.grey[100],
        child: Text(
          'Powered by Ayynova Developer Ayyman Shojib',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14.0, color: Colors.grey[600]),
        ),
      ),
    );
  }

  /// Handle number button press
  void _onNumberPressed(String number) {
    setState(() {
      _phoneNumber += number;
    });

    // Speak number if enabled
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    if (settings.settings.speakNumbersEnabled) {
      AudioService.speakNumber(number);
    }
  }

  /// Make a phone call
  void _makeCall() async {
    if (_phoneNumber.isEmpty) return;

    setState(() {
      _isCalling = true;
    });

    try {
      // Make the call
      final success = await PhoneService.makeCall(_phoneNumber);

      if (success) {
        // Add to call history
        await _addToCallHistory(CallType.outgoing);

        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Calling ${PhoneService.formatPhoneNumber(_phoneNumber)}...',
                style: const TextStyle(fontSize: 18.0),
              ),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } else {
        // Show error message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                'Failed to make call',
                style: TextStyle(fontSize: 18.0),
              ),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      print('Error making call: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e', style: const TextStyle(fontSize: 18.0)),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isCalling = false;
        _phoneNumber = '';
      });
    }
  }

  /// End call
  void _endCall() async {
    setState(() {
      _isCalling = false;
      _phoneNumber = '';
    });

    await AudioService.playLongVibration();

    if (mounted) {
      Navigator.pop(context);
    }
  }

  /// Delete last digit
  Future<void> _deleteLastDigit() async {
    if (_phoneNumber.isNotEmpty) {
      setState(() {
        _phoneNumber = _phoneNumber.substring(0, _phoneNumber.length - 1);
      });
      await AudioService.playButtonClick();
    }
  }

  /// Add call to history
  Future<void> _addToCallHistory(CallType callType) async {
    final callRecord = CallHistoryModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      contactName: 'Unknown',
      phoneNumber: _phoneNumber,
      callTime: DateTime.now(),
      callType: callType,
      callDuration: callType == CallType.missed ? null : Duration.zero,
    );

    await StorageRepository.addCallRecord(callRecord);
  }
}
