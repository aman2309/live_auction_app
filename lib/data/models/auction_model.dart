import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/auction_entity.dart';

class AuctionModel extends AuctionEntity {
  const AuctionModel({
    required super.id,
    required super.title,
    required super.description,
    required super.images,
    super.category,
    required super.startingPrice,
    required super.currentPrice,
    super.minimumIncrement = 1.0,
    required super.sellerId,
    super.sellerName,
    super.sellerPhotoURL,
    required super.status,
    required super.startTime,
    required super.endTime,
    super.winnerId,
    super.winnerBidId,
    super.highestBidId,
    required super.participantsCount,
    required super.bidsCount,
    required super.createdAt,
    required super.updatedAt,
  });

  factory AuctionModel.fromMap(Map<String, dynamic> map, String id) {
    return AuctionModel(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      images: List<String>.from(map['images'] ?? []),
      category: map['category'],
      startingPrice: (map['startingPrice'] ?? 0).toDouble(),
      currentPrice: (map['currentPrice'] ?? 0).toDouble(),
      minimumIncrement: (map['minimumIncrement'] ?? 1.0).toDouble(),
      sellerId: map['sellerId'] ?? '',
      sellerName: map['sellerName'],
      sellerPhotoURL: map['sellerPhotoURL'],
      status: AuctionStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => AuctionStatus.pending,
      ),
      startTime: (map['startTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
      endTime: (map['endTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
      winnerId: map['winnerId'],
      winnerBidId: map['winnerBidId'],
      highestBidId: map['highestBidId'],
      participantsCount: map['participantsCount'] ?? 0,
      bidsCount: map['bidsCount'] ?? 0,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  factory AuctionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AuctionModel.fromMap(data, doc.id);
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'images': images,
      'category': category,
      'startingPrice': startingPrice,
      'currentPrice': currentPrice,
      'minimumIncrement': minimumIncrement,
      'sellerId': sellerId,
      'sellerName': sellerName,
      'sellerPhotoURL': sellerPhotoURL,
      'status': status.name,
      'startTime': FieldValue.serverTimestamp(),
      'endTime': FieldValue.serverTimestamp(),
      'winnerId': winnerId,
      'winnerBidId': winnerBidId,
      'highestBidId': highestBidId,
      'participantsCount': participantsCount,
      'bidsCount': bidsCount,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  AuctionModel copyWith({
    String? id,
    String? title,
    String? description,
    List<String>? images,
    String? category,
    double? startingPrice,
    double? currentPrice,
    double? minimumIncrement,
    AuctionStatus? status,
    String? winnerId,
    String? winnerBidId,
    String? highestBidId,
    int? participantsCount,
    int? bidsCount,
  }) {
    return AuctionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      images: images ?? this.images,
      category: category ?? this.category,
      startingPrice: startingPrice ?? this.startingPrice,
      currentPrice: currentPrice ?? this.currentPrice,
      minimumIncrement: minimumIncrement ?? this.minimumIncrement,
      sellerId: sellerId,
      sellerName: sellerName,
      sellerPhotoURL: sellerPhotoURL,
      status: status ?? this.status,
      startTime: startTime,
      endTime: endTime,
      winnerId: winnerId ?? this.winnerId,
      winnerBidId: winnerBidId ?? this.winnerBidId,
      highestBidId: highestBidId ?? this.highestBidId,
      participantsCount: participantsCount ?? this.participantsCount,
      bidsCount: bidsCount ?? this.bidsCount,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
