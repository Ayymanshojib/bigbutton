import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/themes/app_theme.dart';
import '../../core/services/audio_service.dart';
import '../../core/services/phone_service.dart';
import '../../data/models/contact_model.dart';
import '../../data/models/call_history_model.dart';
import '../../data/repositories/storage_repository.dart';

/// Speed Dial Screen with photo-based contacts
class SpeedDialScreen extends StatefulWidget {
  const SpeedDialScreen({super.key});

  @override
  State<SpeedDialScreen> createState() => _SpeedDialScreenState();
}

class _SpeedDialScreenState extends State<SpeedDialScreen> {
  List<ContactModel> _contacts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSpeedDialContacts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Speed Dial',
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
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white, size: 32.0),
            onPressed: _addContact,
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppTheme.callButtonColor,
                  ),
                ),
              )
            : _contacts.isEmpty
            ? _buildEmptyState()
            : _buildContactsGrid(),
      ),
    );
  }

  /// Build empty state when no contacts
  Widget _buildEmptyState() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.contact_phone, size: 120.0, color: Colors.grey[400]),
            const SizedBox(height: 24.0),
            Text(
              'No Speed Dial Contacts',
              style: TextStyle(
                fontSize: AppConstants.largeFontSize,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16.0),
            Text(
              'Tap the + button to add contacts for quick dialing',
              style: TextStyle(fontSize: 20.0, color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32.0),
            ElevatedButton(
              onPressed: _addContact,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.callButtonColor,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32.0,
                  vertical: 16.0,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.0),
                ),
              ),
              child: const Text(
                'Add Contact',
                style: TextStyle(
                  fontSize: AppConstants.largeFontSize,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build contacts grid
  Widget _buildContactsGrid() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16.0,
          mainAxisSpacing: 16.0,
          childAspectRatio: 0.8,
        ),
        itemCount: _contacts.length,
        itemBuilder: (context, index) {
          final contact = _contacts[index];
          return _buildContactCard(contact);
        },
      ),
    );
  }

  /// Build individual contact card
  Widget _buildContactCard(ContactModel contact) {
    return Card(
      elevation: 6.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
      child: InkWell(
        onTap: () => _callContact(contact),
        borderRadius: BorderRadius.circular(16.0),
        child: Container(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Contact photo or default icon
              CircleAvatar(
                radius: 40.0,
                backgroundColor: AppTheme.callButtonColor,
                child: contact.imagePath != null
                    ? ClipOval(
                        child: Image.asset(
                          contact.imagePath!,
                          width: 80.0,
                          height: 80.0,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return _buildDefaultAvatar(contact);
                          },
                        ),
                      )
                    : _buildDefaultAvatar(contact),
              ),
              const SizedBox(height: 12.0),
              // Contact name
              Text(
                contact.name,
                style: const TextStyle(
                  fontSize: 20.0,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4.0),
              // Phone number
              Text(
                PhoneService.formatPhoneNumber(contact.phoneNumber),
                style: TextStyle(fontSize: 16.0, color: Colors.grey[600]),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8.0),
              // Call button
              Icon(Icons.call, color: AppTheme.callButtonColor, size: 24.0),
            ],
          ),
        ),
      ),
    );
  }

  /// Build default avatar with initial
  Widget _buildDefaultAvatar(ContactModel contact) {
    return Text(
      contact.name.isNotEmpty ? contact.name[0].toUpperCase() : '?',
      style: const TextStyle(
        fontSize: 32.0,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );
  }

  /// Load speed dial contacts
  Future<void> _loadSpeedDialContacts() async {
    try {
      final contacts = await StorageRepository.getSpeedDialContacts();
      setState(() {
        _contacts = contacts;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading speed dial contacts: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// Add new contact
  Future<void> _addContact() async {
    await AudioService.playButtonClick();

    // TODO: Implement contact picker or manual entry
    // For now, show a demo dialog
    _showAddContactDialog();
  }

  /// Show add contact dialog
  void _showAddContactDialog() {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Add Speed Dial Contact',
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

                await StorageRepository.addSpeedDialContact(contact);
                await _loadSpeedDialContacts();

                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '${contact.name} added to speed dial',
                        style: const TextStyle(fontSize: 18.0),
                      ),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              }
            },
            child: const Text('Add', style: TextStyle(fontSize: 18.0)),
          ),
        ],
      ),
    );
  }

  /// Call contact
  Future<void> _callContact(ContactModel contact) async {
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
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                'Failed to make call',
                style: TextStyle(fontSize: 18.0),
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print('Error calling contact: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e', style: const TextStyle(fontSize: 18.0)),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
