import 'package:equatable/equatable.dart';

class BidEntity extends Equatable {
  final String id;
  final String auctionId;
  final String bidderId;
  final String? bidderName;
  final String? bidderPhotoURL;
  final double amount;
  final bool isWinning;
  final DateTime createdAt;

  const BidEntity({
    required this.id,
    required this.auctionId,
    required this.bidderId,
    this.bidderName,
    this.bidderPhotoURL,
    required this.amount,
    this.isWinning = false,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        auctionId,
        bidderId,
        bidderName,
        amount,
        isWinning,
        createdAt,
      ];
}
