import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../repositories/auction_repository.dart';
import '../../../core/errors/failures/failure.dart';

class DeleteAuctionUseCase {
  final AuctionRepository repository;

  DeleteAuctionUseCase(this.repository);

  Future<Either<Failure, void>> call(DeleteAuctionParams params) {
    return repository.deleteAuction(params.auctionId);
  }
}

class DeleteAuctionParams extends Equatable {
  final String auctionId;

  const DeleteAuctionParams({required this.auctionId});

  @override
  List<Object> get props => [auctionId];
}
