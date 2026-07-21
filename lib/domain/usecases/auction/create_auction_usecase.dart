import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../entities/auction_entity.dart';
import '../../repositories/auction_repository.dart';
import '../../../core/errors/failures/failure.dart';

class CreateAuctionUseCase {
  final AuctionRepository repository;

  CreateAuctionUseCase(this.repository);

  Future<Either<Failure, AuctionEntity>> call(CreateAuctionParams params) {
    return repository.createAuction(params.auction);
  }
}

class CreateAuctionParams extends Equatable {
  final AuctionEntity auction;

  const CreateAuctionParams({required this.auction});

  @override
  List<Object> get props => [auction];
}
