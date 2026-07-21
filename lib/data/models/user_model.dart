import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.email,
    required super.displayName,
    super.photoURL,
    super.phoneNumber,
    super.bio,
    super.fcmToken,
    super.emailVerified = false,
    super.status = UserProfileStatus.active,
    super.rating = 0.0,
    super.totalAuctions = 0,
    super.totalBids = 0,
    super.totalWins = 0,
    required super.createdAt,
    required super.updatedAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      id: id,
      email: map['email'] ?? '',
      displayName: map['displayName'] ?? '',
      photoURL: map['photoURL'],
      phoneNumber: map['phoneNumber'],
      bio: map['bio'],
      fcmToken: map['fcmToken'],
      emailVerified: map['emailVerified'] ?? false,
      status: _parseStatus(map['status']),
      rating: (map['rating'] ?? 0).toDouble(),
      totalAuctions: map['totalAuctions'] ?? 0,
      totalBids: map['totalBids'] ?? 0,
      totalWins: map['totalWins'] ?? 0,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel.fromMap(data, doc.id);
  }

  factory UserModel.fromUserEntity(UserEntity user) {
    return UserModel(
      id: user.id,
      email: user.email,
      displayName: user.displayName,
      photoURL: user.photoURL,
      phoneNumber: user.phoneNumber,
      bio: user.bio,
      fcmToken: user.fcmToken,
      emailVerified: user.emailVerified,
      status: user.status,
      rating: user.rating,
      totalAuctions: user.totalAuctions,
      totalBids: user.totalBids,
      totalWins: user.totalWins,
      createdAt: user.createdAt,
      updatedAt: user.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'displayName': displayName,
      'photoURL': photoURL,
      'phoneNumber': phoneNumber,
      'bio': bio,
      'fcmToken': fcmToken,
      'emailVerified': emailVerified,
      'status': status.name,
      'rating': rating,
      'totalAuctions': totalAuctions,
      'totalBids': totalBids,
      'totalWins': totalWins,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Map<String, dynamic> toSyncMap() {
    return {
      'email': email,
      'displayName': displayName,
      'photoURL': photoURL,
      'emailVerified': emailVerified,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  UserModel copyWith({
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
    return UserModel(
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

  static UserProfileStatus _parseStatus(dynamic value) {
    if (value == null) return UserProfileStatus.active;
    return UserProfileStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => UserProfileStatus.active,
    );
  }
}
