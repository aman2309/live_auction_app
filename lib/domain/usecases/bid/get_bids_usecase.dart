import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../entities/bid_entity.dart';
import '../../repositories/bid_repository.dart';
import '../../../core/errors/failures/failure.dart';

class GetBidsUseCase {
  final BidRepository repository;

  GetBidsUseCase(this.repository);

  Future<Either<Failure, List<BidEntity>>> call(GetBidsParams params) {
    return repository.getBidsByAuction(params.auctionId);
  }
}

class GetBidsParams extends Equatable {
  final String auctionId;

  const GetBidsParams({required this.auctionId});

  @override
  List<Object> get props => [auctionId];
}
