import 'package:equatable/equatable.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../entities/bid_entity.dart';

class PaginatedBidsResult extends Equatable {
  final List<BidEntity> bids;
  final DocumentSnapshot? lastDocument;
  final bool hasReachedEnd;

  const PaginatedBidsResult({
    required this.bids,
    this.lastDocument,
    required this.hasReachedEnd,
  });

  @override
  List<Object?> get props => [bids, lastDocument, hasReachedEnd];
}
