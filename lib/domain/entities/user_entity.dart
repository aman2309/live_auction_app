import 'package:equatable/equatable.dart';

enum UserProfileStatus { active, suspended, banned }

class UserEntity extends Equatable {
  final String id;
  final String email;
  final String displayName;
  final String? photoURL;
  final String? phoneNumber;
  final String? bio;
  final String? fcmToken;
  final bool emailVerified;
  final UserProfileStatus status;
  final double rating;
  final int totalAuctions;
  final int totalBids;
  final int totalWins;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserEntity({
    required this.id,
    required this.email,
    required this.displayName,
    this.photoURL,
    this.phoneNumber,
    this.bio,
    this.fcmToken,
    this.emailVerified = false,
    this.status = UserProfileStatus.active,
    this.rating = 0.0,
    this.totalAuctions = 0,
    this.totalBids = 0,
    this.totalWins = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isActive => status == UserProfileStatus.active;
  bool get isSuspended => status == UserProfileStatus.suspended;
  bool get isBanned => status == UserProfileStatus.banned;

  UserEntity copyWith({
    String? id,
    String? email,
    String? displayName,
    String? photoURL,
    String? phoneNumber,
    String? bio,
    String? fcmToken,
    bool? emailVerified,
    UserProfileStatus? status,
    double? rating,
    int? totalAuctions,
    int? totalBids,
    int? totalWins,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserEntity(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoURL: photoURL ?? this.photoURL,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      bio: bio ?? this.bio,
      fcmToken: fcmToken ?? this.fcmToken,
      emailVerified: emailVerified ?? this.emailVerified,
      status: status ?? this.status,
      rating: rating ?? this.rating,
      totalAuctions: totalAuctions ?? this.totalAuctions,
      totalBids: totalBids ?? this.totalBids,
      totalWins: totalWins ?? this.totalWins,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        email,
        displayName,
        photoURL,
        phoneNumber,
        bio,
        fcmToken,
        emailVerified,
        status,
        rating,
        totalAuctions,
        totalBids,
        totalWins,
        createdAt,
        updatedAt,
      ];
}
