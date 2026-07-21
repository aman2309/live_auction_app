import 'package:equatable/equatable.dart';

enum WinnerStatus { pending, confirmed, disputed }

class WinnerEntity extends Equatable {
  final String id;
  final String auctionId;
  final String auctionTitle;
  final String winnerId;
  final String winnerName;
  final String? winnerPhotoURL;
  final String winningBidId;
  final double winningAmount;
  final String sellerId;
  final WinnerStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  const WinnerEntity({
    required this.id,
    required this.auctionId,
    required this.auctionTitle,
    required this.winnerId,
    required this.winnerName,
    this.winnerPhotoURL,
    required this.winningBidId,
    required this.winningAmount,
    required this.sellerId,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isPending => status == WinnerStatus.pending;
  bool get isConfirmed => status == WinnerStatus.confirmed;
  bool get isDisputed => status == WinnerStatus.disputed;

  @override
  List<Object?> get props => [
        id,
        auctionId,
        auctionTitle,
        winnerId,
        winnerName,
        winningBidId,
        winningAmount,
        sellerId,
        status,
        createdAt,
        updatedAt,
      ];
}
