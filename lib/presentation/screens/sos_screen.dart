import 'package:flutter/material.dart';
import 'dart:async';
import '../../core/constants/app_constants.dart';
import '../../core/themes/app_theme.dart';
import '../../core/services/audio_service.dart';
import '../../core/services/phone_service.dart';
import '../../data/models/contact_model.dart';
import '../../data/models/call_history_model.dart';
import '../../data/repositories/storage_repository.dart';

/// SOS Screen with emergency contact functionality
class SosScreen extends StatefulWidget {
  const SosScreen({super.key});

  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends State<SosScreen> {
  List<ContactModel> _sosContacts = [];
  bool _isLoading = true;
  bool _isEmergencyActive = false;
  Timer? _sosTimer;
  int _sosCountdown = AppConstants.sosLongPressDuration;

  @override
  void initState() {
    super.initState();
    _loadSosContacts();
  }

  @override
  void dispose() {
    _sosTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Emergency SOS',
          style: TextStyle(
            fontSize: AppConstants.largeFontSize,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppTheme.sosButtonColor,
        elevation: 4,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 32.0),
          onPressed: () async {
            await AudioService.playButtonClick();
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.white, size: 32.0),
            onPressed: _editSosContacts,
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppTheme.sosButtonColor,
                  ),
                ),
              )
            : Column(
                children: [
                  // Warning message
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.all(16.0),
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(16.0),
                      border: Border.all(
                        color: AppTheme.sosButtonColor,
                        width: 2.0,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.warning,
                          size: 48.0,
                          color: AppTheme.sosButtonColor,
                        ),
                        const SizedBox(height: 8.0),
                        const Text(
                          'EMERGENCY ASSISTANCE',
                          style: TextStyle(
                            fontSize: 24.0,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.sosButtonColor,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8.0),
                        const Text(
                          'Press and hold the SOS button for ${AppConstants.sosLongPressDuration} seconds to call emergency contacts',
                          style: TextStyle(
                            fontSize: 18.0,
                            color: AppTheme.sosButtonColor,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),

                  // SOS Button
                  Expanded(
                    child: Center(
                      child: GestureDetector(
                        onTapDown: (details) => _startSosCountdown(details),
                        onTapUp: (details) => _cancelSosCountdown(),
                        onTapCancel: () => _cancelSosCountdown(),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: _isEmergencyActive ? 220.0 : 200.0,
                          height: _isEmergencyActive ? 220.0 : 200.0,
                          decoration: BoxDecoration(
                            color: _isEmergencyActive
                                ? Colors.red[800]
                                : AppTheme.sosButtonColor,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.red.withOpacity(0.3),
                                spreadRadius: _isEmergencyActive ? 10 : 5,
                                blurRadius: _isEmergencyActive ? 20 : 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (_isEmergencyActive) ...[
                                const Text(
                                  'RELEASE TO CANCEL',
                                  style: TextStyle(
                                    fontSize: 20.0,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 8.0),
                                Text(
                                  '$_sosCountdown',
                                  style: const TextStyle(
                                    fontSize: 48.0,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ] else ...[
                                const Icon(
                                  Icons.emergency,
                                  size: 80.0,
                                  color: Colors.white,
                                ),
                                const SizedBox(height: 8.0),
                                const Text(
                                  'SOS',
                                  style: TextStyle(
                                    fontSize: 36.0,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const Text(
                                  'PRESS & HOLD',
                                  style: TextStyle(
                                    fontSize: 16.0,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Emergency contacts list
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Emergency Contacts (${_sosContacts.length})',
                            style: const TextStyle(
                              fontSize: 20.0,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(height: 8.0),
                          if (_sosContacts.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16.0),
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                              child: const Text(
                                'No emergency contacts configured. Tap the edit button to add contacts.',
                                style: TextStyle(
                                  fontSize: 16.0,
                                  color: Colors.grey,
                                ),
                              ),
                            )
                          else
                            ..._sosContacts.map(
                              (contact) => _buildContactTile(contact),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  /// Build contact tile
  Widget _buildContactTile(ContactModel contact) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8.0),
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20.0,
            backgroundColor: AppTheme.sosButtonColor,
            child: Text(
              contact.name.isNotEmpty ? contact.name[0].toUpperCase() : '?',
              style: const TextStyle(
                fontSize: 18.0,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 12.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  contact.name,
                  style: const TextStyle(
                    fontSize: 18.0,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                Text(
                  PhoneService.formatPhoneNumber(contact.phoneNumber),
                  style: TextStyle(fontSize: 14.0, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.call, color: AppTheme.sosButtonColor),
            onPressed: () => _callEmergencyContact(contact),
          ),
        ],
      ),
    );
  }

  /// Load SOS contacts
  Future<void> _loadSosContacts() async {
    try {
      final contacts = await StorageRepository.getSosContacts();
      setState(() {
        _sosContacts = contacts;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading SOS contacts: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// Start SOS countdown
  void _startSosCountdown(TapDownDetails details) async {
    if (_sosContacts.isEmpty) {
      _showNoContactsWarning();
      return;
    }

    setState(() {
      _isEmergencyActive = true;
      _sosCountdown = AppConstants.sosLongPressDuration;
    });

    await AudioService.playLongVibration();

    _sosTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _sosCountdown--;
      });

      if (_sosCountdown <= 0) {
        timer.cancel();
        _triggerEmergencyCall();
      }
    });
  }

  /// Cancel SOS countdown
  void _cancelSosCountdown() {
    _sosTimer?.cancel();
    setState(() {
      _isEmergencyActive = false;
      _sosCountdown = AppConstants.sosLongPressDuration;
    });
  }

  /// Trigger emergency call
  Future<void> _triggerEmergencyCall() async {
    setState(() {
      _isEmergencyActive = false;
    });

    await AudioService.playLongVibration();

    // Call all emergency contacts sequentially
    for (final contact in _sosContacts) {
      try {
        await PhoneService.makeCall(contact.phoneNumber);

        // Add to call history
        final callRecord = CallHistoryModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          contactName: contact.name,
          phoneNumber: contact.phoneNumber,
          callTime: DateTime.now(),
          callType: CallType.outgoing,
          callDuration: Duration.zero,
        );

        await StorageRepository.addCallRecord(callRecord);

        // Wait a bit between calls
        await Future.delayed(const Duration(seconds: 2));
      } catch (e) {
        print('Error calling emergency contact ${contact.name}: $e');
      }
    }

    if (mounted) {
      _showEmergencyActivatedDialog();
    }
  }

  /// Call individual emergency contact
  Future<void> _callEmergencyContact(ContactModel contact) async {
    await AudioService.playButtonClick();

    try {
      final success = await PhoneService.makeCall(contact.phoneNumber);

      if (success) {
        // Add to call history
        final callRecord = CallHistoryModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          contactName: contact.name,
          phoneNumber: contact.phoneNumber,
          callTime: DateTime.now(),
          callType: CallType.outgoing,
          callDuration: Duration.zero,
        );

        await StorageRepository.addCallRecord(callRecord);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Calling ${contact.name}...',
                style: const TextStyle(fontSize: 18.0),
              ),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      print('Error calling emergency contact: $e');
    }
  }

  /// Edit SOS contacts
  Future<void> _editSosContacts() async {
    await AudioService.playButtonClick();

    // TODO: Implement SOS contact editor
    _showAddSosContactDialog();
  }

  /// Show add SOS contact dialog
  void _showAddSosContactDialog() {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Add Emergency Contact',
          style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
              ),
              style: const TextStyle(fontSize: 18.0),
            ),
            const SizedBox(height: 16.0),
            TextField(
              controller: phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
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
              if (nameController.text.trim().isNotEmpty &&
                  phoneController.text.trim().isNotEmpty) {
                final contact = ContactModel(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: nameController.text.trim(),
                  phoneNumber: phoneController.text.trim(),
                  createdAt: DateTime.now(),
                );

                await StorageRepository.addSosContact(contact);
                await _loadSosContacts();

                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '${contact.name} added as emergency contact',
                        style: const TextStyle(fontSize: 18.0),
                      ),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.sosButtonColor,
            ),
            child: const Text(
              'Add',
              style: TextStyle(fontSize: 18.0, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  /// Show no contacts warning
  void _showNoContactsWarning() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'No Emergency Contacts',
          style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Please add emergency contacts before using the SOS feature.',
          style: TextStyle(fontSize: 18.0),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _editSosContacts();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.sosButtonColor,
            ),
            child: const Text(
              'Add Contacts',
              style: TextStyle(fontSize: 18.0, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  /// Show emergency activated dialog
  void _showEmergencyActivatedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Emergency Activated',
          style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Emergency contacts have been called. Help is on the way.',
          style: TextStyle(fontSize: 18.0),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.sosButtonColor,
            ),
            child: const Text(
              'OK',
              style: TextStyle(fontSize: 18.0, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
