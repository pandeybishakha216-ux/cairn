import 'package:cloud_firestore/cloud_firestore.dart';

/// The user's profile document, stored at `users/{uid}` in Firestore.
/// Shared by the whole team. Email is NOT stored here because profiles are
/// public — Firebase Auth already keeps the email privately.
class AppUser {
  const AppUser({
    required this.uid,
    required this.username,
    required this.displayName,
    this.photoUrl,
    this.bio = '',
    this.experienceLevel = 'beginner', // beginner | intermediate | expert
    this.preferredDifficulty = 'easy', // easy | moderate | hard
    this.maxDistanceKm = 10,
    this.xp = 0,
    this.level = 1,
    this.isPublic = true,
    this.createdAt,
  });

  final String uid;
  final String username;
  final String displayName;
  final String? photoUrl;
  final String bio;
  final String experienceLevel;
  final String preferredDifficulty;
  final double maxDistanceKm;
  final int xp;
  final int level;
  final bool isPublic;
  final DateTime? createdAt;

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'username': username,
    'usernameLower': username.toLowerCase(),
    'displayName': displayName,
    'displayNameLower': displayName.toLowerCase(),
    'photoUrl': photoUrl,
    'bio': bio,
    'experienceLevel': experienceLevel,
    'preferences': {
      'difficulty': preferredDifficulty,
      'maxDistanceKm': maxDistanceKm,
    },
    'xp': xp,
    'level': level,
    'isPublic': isPublic,
    'createdAt': createdAt == null
        ? FieldValue.serverTimestamp()
        : Timestamp.fromDate(createdAt!),
  };

  factory AppUser.fromMap(Map<String, dynamic> map) {
    final prefs = (map['preferences'] as Map<String, dynamic>?) ?? const {};
    return AppUser(
      uid: map['uid'] as String,
      username: map['username'] as String? ?? '',
      displayName: map['displayName'] as String? ?? '',
      photoUrl: map['photoUrl'] as String?,
      bio: map['bio'] as String? ?? '',
      experienceLevel: map['experienceLevel'] as String? ?? 'beginner',
      preferredDifficulty: prefs['difficulty'] as String? ?? 'easy',
      maxDistanceKm: (prefs['maxDistanceKm'] as num?)?.toDouble() ?? 10,
      xp: (map['xp'] as num?)?.toInt() ?? 0,
      level: (map['level'] as num?)?.toInt() ?? 1,
      isPublic: map['isPublic'] as bool? ?? true,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}