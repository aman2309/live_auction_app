import 'package:equatable/equatable.dart';

enum AuctionStatus { pending, active, ended, completed, cancelled }

extension AuctionStatusX on AuctionStatus {
  String get label {
    switch (this) {
      case AuctionStatus.pending:
        return 'Upcoming';
      case AuctionStatus.active:
        return 'Live';
      case AuctionStatus.ended:
        return 'Ended';
      case AuctionStatus.completed:
        return 'Completed';
      case AuctionStatus.cancelled:
        return 'Cancelled';
    }
  }

  String get dbValue {
    switch (this) {
      case AuctionStatus.pending:
        return 'pending';
      case AuctionStatus.active:
        return 'active';
      case AuctionStatus.ended:
        return 'ended';
      case AuctionStatus.completed:
        return 'completed';
      case AuctionStatus.cancelled:
        return 'cancelled';
    }
  }

  static AuctionStatus fromDb(String value) {
    switch (value) {
      case 'pending':
        return AuctionStatus.pending;
      case 'active':
        return AuctionStatus.active;
      case 'ended':
        return AuctionStatus.ended;
      case 'completed':
        return AuctionStatus.completed;
      case 'cancelled':
        return AuctionStatus.cancelled;
      default:
        return AuctionStatus.pending;
    }
  }
}

class AuctionEntity extends Equatable {
  final String id;
  final String title;
  final String description;
  final List<String> images;
  final String? category;
  final double startingPrice;
  final double currentPrice;
  final double minimumIncrement;
  final String sellerId;
  final String? sellerName;
  final String? sellerPhotoURL;
  final AuctionStatus status;
  final DateTime startTime;
  final DateTime endTime;
  final String? winnerId;
  final String? winnerBidId;
  final String? highestBidId;
  final int participantsCount;
  final int bidsCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  const AuctionEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.images,
    this.category,
    required this.startingPrice,
    required this.currentPrice,
    this.minimumIncrement = 1.0,
    required this.sellerId,
    this.sellerName,
    this.sellerPhotoURL,
    required this.status,
    required this.startTime,
    required this.endTime,
    this.winnerId,
    this.winnerBidId,
    this.highestBidId,
    this.participantsCount = 0,
    this.bidsCount = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isActive => status == AuctionStatus.active;
  bool get isEnded => status == AuctionStatus.ended;
  bool get isPending => status == AuctionStatus.pending;
  bool get isCancelled => status == AuctionStatus.cancelled;
  bool get isCompleted => status == AuctionStatus.completed;

  Duration get timeRemaining {
    final remaining = endTime.difference(DateTime.now());
    return remaining.isNegative ? Duration.zero : remaining;
  }

  double get minimumBid => currentPrice + minimumIncrement;

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        images,
        category,
        startingPrice,
        currentPrice,
        minimumIncrement,
        sellerId,
        status,
        startTime,
        endTime,
        winnerId,
        winnerBidId,
        highestBidId,
        participantsCount,
        bidsCount,
        createdAt,
        updatedAt,
      ];
}
