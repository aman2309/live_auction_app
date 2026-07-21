import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/winner_entity.dart';

class WinnerModel extends WinnerEntity {
  const WinnerModel({
    required super.id,
    required super.auctionId,
    required super.auctionTitle,
    required super.winnerId,
    required super.winnerName,
    super.winnerPhotoURL,
    required super.winningBidId,
    required super.winningAmount,
    required super.sellerId,
    required super.status,
    required super.createdAt,
    required super.updatedAt,
  });

  factory WinnerModel.fromMap(Map<String, dynamic> map, String id) {
    return WinnerModel(
      id: id,
      auctionId: map['auctionId'] ?? '',
      auctionTitle: map['auctionTitle'] ?? '',
      winnerId: map['winnerId'] ?? '',
      winnerName: map['winnerName'] ?? 'Anonymous',
      winnerPhotoURL: map['winnerPhotoURL'],
      winningBidId: map['winningBidId'] ?? '',
      winningAmount: (map['winningAmount'] ?? 0).toDouble(),
      sellerId: map['sellerId'] ?? '',
      status: WinnerStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => WinnerStatus.pending,
      ),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  factory WinnerModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return WinnerModel.fromMap(data, doc.id);
  }
}
