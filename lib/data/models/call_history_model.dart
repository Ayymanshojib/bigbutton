/// Call history model for tracking recent calls
class CallHistoryModel {
  final String id;
  final String contactName;
  final String phoneNumber;
  final DateTime callTime;
  final CallType callType; // incoming, outgoing, missed
  final Duration? callDuration; // null for missed calls
  
  const CallHistoryModel({
    required this.id,
    required this.contactName,
    required this.phoneNumber,
    required this.callTime,
    required this.callType,
    this.callDuration,
  });
  
  /// Create call history from JSON
  factory CallHistoryModel.fromJson(Map<String, dynamic> json) {
    return CallHistoryModel(
      id: json['id'] as String,
      contactName: json['contactName'] as String,
      phoneNumber: json['phoneNumber'] as String,
      callTime: DateTime.parse(json['callTime'] as String),
      callType: CallType.values.firstWhere(
        (type) => type.toString() == 'CallType.${json['callType']}',
        orElse: () => CallType.outgoing,
      ),
      callDuration: json['callDuration'] != null 
          ? Duration(seconds: json['callDuration'] as int)
          : null,
    );
  }
  
  /// Convert call history to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'contactName': contactName,
      'phoneNumber': phoneNumber,
      'callTime': callTime.toIso8601String(),
      'callType': callType.toString().split('.').last,
      'callDuration': callDuration?.inSeconds,
    };
  }
  
  /// Create a copy with updated values
  CallHistoryModel copyWith({
    String? id,
    String? contactName,
    String? phoneNumber,
    DateTime? callTime,
    CallType? callType,
    Duration? callDuration,
  }) {
    return CallHistoryModel(
      id: id ?? this.id,
      contactName: contactName ?? this.contactName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      callTime: callTime ?? this.callTime,
      callType: callType ?? this.callType,
      callDuration: callDuration ?? this.callDuration,
    );
  }
  
  /// Get formatted call duration string
  String get formattedDuration {
    if (callDuration == null) return '';
    
    final minutes = callDuration!.inMinutes;
    final seconds = callDuration!.inSeconds % 60;
    
    if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    } else {
      return '${seconds}s';
    }
  }
  
  /// Get formatted time string
  String get formattedTime {
    final now = DateTime.now();
    final difference = now.difference(callTime);
    
    if (difference.inDays == 0) {
      // Today - show time only
      return '${callTime.hour.toString().padLeft(2, '0')}:${callTime.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      // Yesterday
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      // This week
      return ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][callTime.weekday - 1];
    } else {
      // Older - show date
      return '${callTime.day}/${callTime.month}/${callTime.year}';
    }
  }
  
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CallHistoryModel &&
        other.id == id &&
        other.contactName == contactName &&
        other.phoneNumber == phoneNumber &&
        other.callTime == callTime &&
        other.callType == callType &&
        other.callDuration == callDuration;
  }
  
  @override
  int get hashCode {
    return Object.hash(
      id,
      contactName,
      phoneNumber,
      callTime,
      callType,
      callDuration,
    );
  }
  
  @override
  String toString() {
    return 'CallHistoryModel(id: $id, contactName: $contactName, phoneNumber: $phoneNumber, callType: $callType, callDuration: $callDuration)';
  }
}

/// Enum for call types
enum CallType {
  incoming,
  outgoing,
  missed,
}
