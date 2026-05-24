import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String username; // Naming requested by user
  final String phoneNumber;
  final String photoUrl;
  final List<String> favoriteKaraokes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool hasCompletedOnboarding;

  UserModel({
    required this.uid,
    required this.email,
    required this.username,
    required this.phoneNumber,
    required this.photoUrl,
    this.favoriteKaraokes = const [],
    required this.createdAt,
    required this.updatedAt,
    required this.hasCompletedOnboarding,
  });

  // Alias for backward compatibility if needed, but sticking to username for Firestore
  String get displayName => username;

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    DateTime parseDateTime(dynamic value) {
      if (value is String) {
        return DateTime.tryParse(value) ?? DateTime.now();
      } else if (value is Timestamp) {
        return value.toDate();
      }
      return DateTime.now();
    }

    return UserModel(
      uid: doc.id,
      email: data['email'] ?? '',
      username: data['username'] ?? data['displayName'] ?? '',
      phoneNumber: data['phoneNumber'] ?? '',
      photoUrl: data['photoUrl'] ?? '',
      favoriteKaraokes:
          (data['favoriteKaraokes'] as List<dynamic>?)?.cast<String>() ?? [],
      createdAt: parseDateTime(data['createdAt']),
      updatedAt: parseDateTime(data['updatedAt']),
      hasCompletedOnboarding: data['hasCompletedOnboarding'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    String formatISO(DateTime dt) => dt.toUtc().toIso8601String();

    return {
      'email': email,
      'username': username,
      'phoneNumber': phoneNumber,
      'photoUrl': photoUrl,
      'favoriteKaraokes': favoriteKaraokes,
      'createdAt': formatISO(createdAt),
      'updatedAt': formatISO(updatedAt),
      'hasCompletedOnboarding': hasCompletedOnboarding,
    };
  }

  UserModel copyWith({
    String? uid,
    String? email,
    String? username,
    String? phoneNumber,
    String? photoUrl,
    List<String>? favoriteKaraokes,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? hasCompletedOnboarding,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      username: username ?? this.username,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      photoUrl: photoUrl ?? this.photoUrl,
      favoriteKaraokes: favoriteKaraokes ?? this.favoriteKaraokes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
    );
  }
}
