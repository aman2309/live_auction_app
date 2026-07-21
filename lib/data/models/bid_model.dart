import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/bid_entity.dart';

class BidModel extends BidEntity {
  const BidModel({
    required super.id,
    required super.auctionId,
    required super.bidderId,
    super.bidderName,
    super.bidderPhotoURL,
    required super.amount,
    required super.isWinning,
    required super.createdAt,
  });

  factory BidModel.fromMap(Map<String, dynamic> map, String id) {
    return BidModel(
      id: id,
      auctionId: map['auctionId'] ?? '',
      bidderId: map['bidderId'] ?? '',
      bidderName: map['bidderName'],
      bidderPhotoURL: map['bidderPhotoURL'],
      amount: (map['amount'] ?? 0).toDouble(),
      isWinning: map['isWinning'] ?? false,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  factory BidModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BidModel.fromMap(data, doc.id);
  }

  Map<String, dynamic> toMap() {
    return {
      'auctionId': auctionId,
      'bidderId': bidderId,
      'bidderName': bidderName,
      'bidderPhotoURL': bidderPhotoURL,
      'amount': amount,
      'isWinning': isWinning,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  BidModel copyWith({double? amount, bool? isWinning}) {
    return BidModel(
      id: id,
      auctionId: auctionId,
      bidderId: bidderId,
      bidderName: bidderName,
      bidderPhotoURL: bidderPhotoURL,
      amount: amount ?? this.amount,
      isWinning: isWinning ?? this.isWinning,
      createdAt: createdAt,
    );
  }
}
