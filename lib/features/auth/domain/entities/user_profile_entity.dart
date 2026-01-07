import 'package:equatable/equatable.dart';

class UserProfileEntity extends Equatable {
  final String uid;
  final String displayName;
  final String? email;
  final String? photoUrl;
  final String? publicKey;
  final bool isOnline; // حقل جديد
  final DateTime? lastSeen; // حقل جديد

  const UserProfileEntity({
    required this.uid,
    required this.displayName,
    this.email,
    this.photoUrl,
    this.publicKey,
    this.isOnline = false,
    this.lastSeen,
  });

  factory UserProfileEntity.fromMap(Map<String, dynamic> map) {
    return UserProfileEntity(
      uid: map['uid'] ?? '',
      displayName: map['displayName'] ?? '',
      email: map['email'],
      photoUrl: map['photoUrl'],
      publicKey: map['publicKey'],
      isOnline: map['isOnline'] ?? false,
      lastSeen: map['lastSeen'] != null
          ? (map['lastSeen'] as dynamic).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'displayName': displayName,
      'email': email,
      'photoUrl': photoUrl,
      'publicKey': publicKey,
      'isOnline': isOnline,
      'lastSeen': lastSeen,
    };
  }

  @override
  List<Object?> get props =>
      [uid, displayName, email, photoUrl, publicKey, isOnline, lastSeen];
}
