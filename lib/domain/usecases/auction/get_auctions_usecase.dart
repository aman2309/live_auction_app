import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../entities/paginated_auctions_result.dart';
import '../../repositories/auction_repository.dart';
import '../../../core/errors/failures/failure.dart';

class GetAuctionsUseCase {
  final AuctionRepository repository;

  GetAuctionsUseCase(this.repository);

  Future<Either<Failure, PaginatedAuctionsResult>> call(GetAuctionsParams params) {
    return repository.getAuctions(
      status: params.status,
      limit: params.limit,
      orderBy: params.orderBy,
      descending: params.descending,
      startAfter: params.startAfter,
      titleQuery: params.titleQuery,
      category: params.category,
      minPrice: params.minPrice,
      maxPrice: params.maxPrice,
    );
  }
}

class GetAuctionsParams extends Equatable {
  final String? status;
  final int? limit;
  final String? orderBy;
  final bool descending;
  final DocumentSnapshot? startAfter;
  final String? titleQuery;
  final String? category;
  final double? minPrice;
  final double? maxPrice;

  const GetAuctionsParams({
    this.status,
    this.limit,
    this.orderBy,
    this.descending = true,
    this.startAfter,
    this.titleQuery,
    this.category,
    this.minPrice,
    this.maxPrice,
  });

  @override
  List<Object?> get props => [status, limit, orderBy, descending, startAfter, titleQuery, category, minPrice, maxPrice];
}
