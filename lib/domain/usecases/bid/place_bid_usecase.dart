import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../entities/bid_entity.dart';
import '../../repositories/bid_repository.dart';
import '../../../core/errors/failures/failure.dart';

class PlaceBidUseCase {
  final BidRepository repository;

  PlaceBidUseCase(this.repository);

  Future<Either<Failure, BidEntity>> call(PlaceBidParams params) {
    return repository.placeBid(
      auctionId: params.auctionId,
      bidderId: params.bidderId,
      bidderName: params.bidderName,
      bidderPhotoURL: params.bidderPhotoURL,
      amount: params.amount,
    );
  }
}

class PlaceBidParams extends Equatable {
  final String auctionId;
  final String bidderId;
  final String? bidderName;
  final String? bidderPhotoURL;
  final double amount;

  const PlaceBidParams({
    required this.auctionId,
    required this.bidderId,
    this.bidderName,
    this.bidderPhotoURL,
    required this.amount,
  });

  @override
  List<Object?> get props => [auctionId, bidderId, amount];
}
