import 'package:equatable/equatable.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../entities/auction_entity.dart';

class PaginatedAuctionsResult extends Equatable {
  final List<AuctionEntity> auctions;
  final DocumentSnapshot? lastDocument;
  final bool hasReachedEnd;

  const PaginatedAuctionsResult({
    required this.auctions,
    this.lastDocument,
    required this.hasReachedEnd,
  });

  @override
  List<Object?> get props => [auctions, lastDocument, hasReachedEnd];
}
