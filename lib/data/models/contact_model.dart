/// Contact model for speed dial and SOS contacts
class ContactModel {
  final String id;
  final String name;
  final String phoneNumber;
  final String? imagePath; // Local path to contact photo
  final DateTime createdAt;
  final bool isFavorite;
  
  const ContactModel({
    required this.id,
    required this.name,
    required this.phoneNumber,
    this.imagePath,
    required this.createdAt,
    this.isFavorite = false,
  });
  
  /// Create contact from JSON
  factory ContactModel.fromJson(Map<String, dynamic> json) {
    return ContactModel(
      id: json['id'] as String,
      name: json['name'] as String,
      phoneNumber: json['phoneNumber'] as String,
      imagePath: json['imagePath'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      isFavorite: json['isFavorite'] as bool? ?? false,
    );
  }
  
  /// Convert contact to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phoneNumber': phoneNumber,
      'imagePath': imagePath,
      'createdAt': createdAt.toIso8601String(),
      'isFavorite': isFavorite,
    };
  }
  
  /// Create a copy with updated values
  ContactModel copyWith({
    String? id,
    String? name,
    String? phoneNumber,
    String? imagePath,
    DateTime? createdAt,
    bool? isFavorite,
  }) {
    return ContactModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      imagePath: imagePath ?? this.imagePath,
      createdAt: createdAt ?? this.createdAt,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
  
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ContactModel &&
        other.id == id &&
        other.name == name &&
        other.phoneNumber == phoneNumber &&
        other.imagePath == imagePath &&
        other.isFavorite == isFavorite;
  }
  
  @override
  int get hashCode {
    return Object.hash(id, name, phoneNumber, imagePath, isFavorite);
  }
  
  @override
  String toString() {
    return 'ContactModel(id: $id, name: $name, phoneNumber: $phoneNumber, isFavorite: $isFavorite)';
  }
}
