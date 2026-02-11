import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/audio_service.dart';
import '../../core/services/phone_service.dart';
import '../../data/models/call_history_model.dart';
import '../../data/repositories/storage_repository.dart';

/// Call History Screen
class CallHistoryScreen extends StatefulWidget {
  const CallHistoryScreen({super.key});

  @override
  State<CallHistoryScreen> createState() => _CallHistoryScreenState();
}

class _CallHistoryScreenState extends State<CallHistoryScreen> {
  List<CallHistoryModel> _callHistory = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCallHistory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Call History',
          style: TextStyle(
            fontSize: AppConstants.largeFontSize,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.blue,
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
          if (_callHistory.isNotEmpty)
            IconButton(
              icon: const Icon(
                Icons.clear_all,
                color: Colors.white,
                size: 32.0,
              ),
              onPressed: _clearCallHistory,
            ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                ),
              )
            : _callHistory.isEmpty
            ? _buildEmptyState()
            : _buildCallHistoryList(),
      ),
    );
  }

  /// Build empty state
  Widget _buildEmptyState() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 120.0, color: Colors.grey[400]),
            const SizedBox(height: 24.0),
            Text(
              'No Call History',
              style: TextStyle(
                fontSize: AppConstants.largeFontSize,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16.0),
            Text(
              'Your recent calls will appear here',
              style: TextStyle(fontSize: 20.0, color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Build call history list
  Widget _buildCallHistoryList() {
    return RefreshIndicator(
      onRefresh: _loadCallHistory,
      child: ListView.builder(
        itemCount: _callHistory.length,
        itemBuilder: (context, index) {
          final call = _callHistory[index];
          return _buildCallHistoryItem(call);
        },
      ),
    );
  }

  /// Build individual call history item
  Widget _buildCallHistoryItem(CallHistoryModel call) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
      elevation: 2.0,
      child: ListTile(
        contentPadding: const EdgeInsets.all(16.0),
        leading: CircleAvatar(
          radius: 24.0,
          backgroundColor: _getCallTypeColor(call.callType),
          child: Icon(
            _getCallTypeIcon(call.callType),
            color: Colors.white,
            size: 24.0,
          ),
        ),
        title: Text(
          call.contactName,
          style: const TextStyle(
            fontSize: 18.0,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              PhoneService.formatPhoneNumber(call.phoneNumber),
              style: TextStyle(fontSize: 16.0, color: Colors.grey[600]),
            ),
            const SizedBox(height: 4.0),
            Row(
              children: [
                Text(
                  call.formattedTime,
                  style: TextStyle(fontSize: 14.0, color: Colors.grey[500]),
                ),
                if (call.formattedDuration.isNotEmpty) ...[
                  const SizedBox(width: 8.0),
                  Text(
                    '• ${call.formattedDuration}',
                    style: TextStyle(fontSize: 14.0, color: Colors.grey[500]),
                  ),
                ],
              ],
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.call, color: Colors.green, size: 28.0),
          onPressed: () => _callNumber(call.phoneNumber, call.contactName),
        ),
        onTap: () => _callNumber(call.phoneNumber, call.contactName),
      ),
    );
  }

  /// Get call type icon
  IconData _getCallTypeIcon(CallType callType) {
    switch (callType) {
      case CallType.incoming:
        return Icons.call_received;
      case CallType.outgoing:
        return Icons.call_made;
      case CallType.missed:
        return Icons.phone_missed;
    }
  }

  /// Get call type color
  Color _getCallTypeColor(CallType callType) {
    switch (callType) {
      case CallType.incoming:
        return Colors.green;
      case CallType.outgoing:
        return Colors.blue;
      case CallType.missed:
        return Colors.red;
    }
  }

  /// Load call history
  Future<void> _loadCallHistory() async {
    try {
      final history = await StorageRepository.getCallHistory();
      setState(() {
        _callHistory = history;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading call history: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// Call number from history
  Future<void> _callNumber(String phoneNumber, String contactName) async {
    await AudioService.playButtonClick();

    try {
      final success = await PhoneService.makeCall(phoneNumber);

      if (success) {
        // Add to call history as outgoing call
        final callRecord = CallHistoryModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          contactName: contactName,
          phoneNumber: phoneNumber,
          callTime: DateTime.now(),
          callType: CallType.outgoing,
          callDuration: Duration.zero,
        );

        await StorageRepository.addCallRecord(callRecord);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Calling $contactName...',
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
      print('Error calling number: $e');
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

  /// Clear call history
  Future<void> _clearCallHistory() async {
    await AudioService.playButtonClick();

    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Clear Call History',
          style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Are you sure you want to clear all call history? This action cannot be undone.',
          style: TextStyle(fontSize: 18.0),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(fontSize: 18.0)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text(
              'Clear',
              style: TextStyle(fontSize: 18.0, color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await StorageRepository.clearCallHistory();
        await _loadCallHistory();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                'Call history cleared',
                style: TextStyle(fontSize: 18.0),
              ),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        print('Error clearing call history: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Error: $e',
                style: const TextStyle(fontSize: 18.0),
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }
}
