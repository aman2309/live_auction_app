import 'package:cloud_firestore/cloud_firestore.dart';
import 'auction_remote_datasource.dart';
import '../../models/auction_model.dart';
import '../../../core/firebase_services/firestore_service.dart';
import '../../../core/constants/firestore_constants.dart';
import '../../../core/errors/exceptions/app_exceptions.dart';
import 'package:live_auction/domain/entities/paginated_auctions_result.dart';

class AuctionRemoteDataSourceImpl implements AuctionRemoteDataSource {
  final FirestoreService firestoreService;

  AuctionRemoteDataSourceImpl({required this.firestoreService});

  @override
  Future<PaginatedAuctionsResult> getAuctions({
    String? status,
    int? limit,
    String? orderBy,
    bool descending = true,
    DocumentSnapshot? startAfter,
    String? titleQuery,
    String? category,
    double? minPrice,
    double? maxPrice,
  }) async {
    try {
      final effectiveOrderBy =
          titleQuery != null && titleQuery.isNotEmpty
              ? FirestoreConstants.titleField
              : orderBy ?? FirestoreConstants.createdAtField;
      final result = await firestoreService.getDocuments(
        collection: FirestoreConstants.auctionsCollection,
        field: status != null ? FirestoreConstants.statusField : null,
        isEqualTo: status,
        orderBy: effectiveOrderBy,
        descending: descending,
        limit: limit,
        startAfter: startAfter,
        titleQuery: titleQuery,
        category: category,
        minPrice: minPrice,
        maxPrice: maxPrice,
      );
      final auctions = result.docs
          .map((doc) => AuctionModel.fromFirestore(doc))
          .toList();
      final lastDoc = result.docs.isNotEmpty ? result.docs.last : null;
      final hasReachedEnd = result.docs.length < (limit ?? 20);
      return PaginatedAuctionsResult(
        auctions: auctions,
        lastDocument: lastDoc,
        hasReachedEnd: hasReachedEnd,
      );
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<AuctionModel> getAuctionById(String id) async {
    try {
      final doc = await firestoreService.getDocument(
        collection: FirestoreConstants.auctionsCollection,
        docId: id,
      );
      if (!doc.exists) {
        throw const ServerException(message: 'Auction not found');
      }
      return AuctionModel.fromFirestore(doc);
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<AuctionModel> createAuction(AuctionModel auction) async {
    try {
      final docRef = firestoreService.getDocumentRef(
        FirestoreConstants.auctionsCollection,
      );
      final batch = firestoreService.batch();
      batch.set(docRef, {
        ...auction.toMap(),
        FirestoreConstants.bidsCountField: 0,
        FirestoreConstants.highestBidIdField: null,
      });
      batch.update(
        firestoreService.getDocumentRef(
          FirestoreConstants.usersCollection,
          auction.sellerId,
        ),
        {FirestoreConstants.totalAuctionsField: FieldValue.increment(1)},
      );
      await firestoreService.commitBatch(batch);
      return auction.copyWith(id: docRef.id);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> updateAuction(AuctionModel auction) async {
    try {
      await firestoreService.updateDocument(
        collection: FirestoreConstants.auctionsCollection,
        docId: auction.id,
        data: auction.toMap(),
      );
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> deleteAuction(String id) async {
    try {
      await firestoreService.deleteDocument(
        collection: FirestoreConstants.auctionsCollection,
        docId: id,
      );
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<List<AuctionModel>> getAuctionsBySeller(String sellerId) async {
    try {
      final result = await firestoreService.getDocuments(
        collection: FirestoreConstants.auctionsCollection,
        field: FirestoreConstants.sellerIdField,
        isEqualTo: sellerId,
        orderBy: FirestoreConstants.createdAtField,
        descending: true,
      );
      return result.docs
          .map((doc) => AuctionModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Stream<List<AuctionModel>> streamAuctions({
    String? status,
    String? category,
    double? minPrice,
    double? maxPrice,
    String? orderBy,
    bool descending = true,
    int? limit,
  }) {
    return firestoreService
        .collectionStream(
          collection: FirestoreConstants.auctionsCollection,
          field: status != null ? FirestoreConstants.statusField : null,
          isEqualTo: status,
          orderBy: orderBy ?? FirestoreConstants.createdAtField,
          descending: descending,
          limit: limit,
          category: category,
          minPrice: minPrice,
          maxPrice: maxPrice,
        )
        .map((snapshot) => snapshot.docs
            .map((doc) => AuctionModel.fromFirestore(doc))
            .toList());
  }

  @override
  Stream<AuctionModel> streamAuction(String id) {
    return firestoreService
        .documentStream(
          collection: FirestoreConstants.auctionsCollection,
          docId: id,
        )
        .map((doc) => AuctionModel.fromFirestore(doc));
  }
}
