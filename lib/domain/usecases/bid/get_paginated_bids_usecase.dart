import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../entities/paginated_bids_result.dart';
import '../../repositories/bid_repository.dart';
import '../../../core/errors/failures/failure.dart';

class GetPaginatedBidsUseCase {
  final BidRepository repository;

  GetPaginatedBidsUseCase(this.repository);

  Future<Either<Failure, PaginatedBidsResult>> call(
      GetPaginatedBidsParams params) {
    return repository.getBidsByAuctionPaginated(
      auctionId: params.auctionId,
      pageSize: params.pageSize,
      startAfter: params.startAfter,
    );
  }
}

class GetPaginatedBidsParams extends Equatable {
  final String auctionId;
  final int pageSize;
  final DocumentSnapshot? startAfter;

  const GetPaginatedBidsParams({
    required this.auctionId,
    this.pageSize = 20,
    this.startAfter,
  });

  @override
  List<Object?> get props => [auctionId, pageSize, startAfter];
}
