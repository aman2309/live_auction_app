import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../entities/auction_entity.dart';
import '../../repositories/auction_repository.dart';
import '../../../core/errors/failures/failure.dart';

class UpdateAuctionUseCase {
  final AuctionRepository repository;

  UpdateAuctionUseCase(this.repository);

  Future<Either<Failure, void>> call(UpdateAuctionParams params) {
    return repository.updateAuction(params.auction);
  }
}

class UpdateAuctionParams extends Equatable {
  final AuctionEntity auction;

  const UpdateAuctionParams({required this.auction});

  @override
  List<Object> get props => [auction];
}
