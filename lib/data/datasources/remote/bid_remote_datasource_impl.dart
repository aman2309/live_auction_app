import 'package:cloud_firestore/cloud_firestore.dart';
import 'bid_remote_datasource.dart';
import '../../models/bid_model.dart';
import '../../../core/firebase_services/firestore_service.dart';
import '../../../core/constants/firestore_constants.dart';
import '../../../core/errors/exceptions/app_exceptions.dart';
import '../../../core/utils/logger.dart';
import '../../../domain/entities/paginated_bids_result.dart';

class BidRemoteDataSourceImpl implements BidRemoteDataSource {
  final FirestoreService firestoreService;

  BidRemoteDataSourceImpl({required this.firestoreService});

  @override
  Future<List<BidModel>> getBidsByAuction(String auctionId) async {
    try {
      final result = await firestoreService.getDocuments(
        collection: FirestoreConstants.bidsCollection,
        field: FirestoreConstants.auctionIdField,
        isEqualTo: auctionId,
        orderBy: FirestoreConstants.amountField,
        descending: true,
      );
      return result.docs
          .map((doc) => BidModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<PaginatedBidsResult> getBidsByAuctionPaginated({
    required String auctionId,
    int pageSize = 20,
    DocumentSnapshot? startAfter,
  }) async {
    try {
      final result = await firestoreService.getDocuments(
        collection: FirestoreConstants.bidsCollection,
        field: FirestoreConstants.auctionIdField,
        isEqualTo: auctionId,
        orderBy: FirestoreConstants.createdAtField,
        descending: true,
        limit: pageSize,
        startAfter: startAfter,
      );
      final bids = result.docs
          .map((doc) => BidModel.fromFirestore(doc))
          .toList();
      final lastDoc = result.docs.isNotEmpty ? result.docs.last : null;
      final hasReachedEnd = result.docs.length < pageSize;
      return PaginatedBidsResult(
        bids: bids,
        lastDocument: lastDoc,
        hasReachedEnd: hasReachedEnd,
      );
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<BidModel> placeBidTransaction({
    required String auctionId,
    required String bidderId,
    required String? bidderName,
    required String? bidderPhotoURL,
    required double amount,
  }) async {
    final auctionRef = FirebaseFirestore.instance
        .collection(FirestoreConstants.auctionsCollection)
        .doc(auctionId);
    final bidsCollection =
        FirebaseFirestore.instance.collection(FirestoreConstants.bidsCollection);
    final newBidRef = bidsCollection.doc();

    try {
      return await firestoreService.runTransaction((txn) async {
        // ─── STEP 1: READ auction document via txn.get() ───
        // This brings the auction into the transaction's read set.
        // If the auction changes between this read and commit,
        // Firestore will automatically retry the entire transaction.
        final auctionSnap = await txn.get(auctionRef);
        if (!auctionSnap.exists) {
          throw const ServerException(message: 'Auction not found');
        }

        final data = auctionSnap.data()!;
        final status = data[FirestoreConstants.statusField] ?? '';
        final endTime =
            (data['endTime'] as Timestamp?)?.toDate();
        final currentPrice =
            (data[FirestoreConstants.currentPriceField] ?? 0).toDouble();
        final minimumIncrement =
            (data[FirestoreConstants.minimumIncrementField] ?? 1.0).toDouble();
        final sellerId = data[FirestoreConstants.sellerIdField] ?? '';
        final bidsCount = data['bidsCount'] ?? 0;
        final participantsCount = data['participantsCount'] ?? 0;
        final highestBidId =
            data[FirestoreConstants.highestBidIdField] as String?;

        // ─── STEP 2: VALIDATE auction state ───
        if (status != FirestoreConstants.statusActive) {
          throw const ServerException(message: 'Auction is not active');
        }
        if (endTime != null && endTime.isBefore(DateTime.now())) {
          throw const ServerException(message: 'Auction has ended');
        }
        if (bidderId == sellerId) {
          throw const ServerException(
              message: 'Cannot bid on your own auction');
        }

        // ─── STEP 3: READ previous winning bid via txn.get() ───
        // The highestBidId is stored on the auction document, so we
        // can look up the old winner with a single txn.get() — no
        // queries needed. This brings the old bid into the transaction's
        // read set, so if it changes, the transaction retries.
        BidModel? previousWinningBid;
        if (highestBidId != null && highestBidId.isNotEmpty) {
          final oldBidSnap =
              await txn.get(bidsCollection.doc(highestBidId));
          if (oldBidSnap.exists) {
            previousWinningBid = BidModel.fromFirestore(oldBidSnap);
          }
        }

        // ─── STEP 4: VALIDATE bid amount ───
        // Recompute against the LATEST currentPrice (which may have
        // changed if the transaction was retried by Firestore).
        if (amount <= currentPrice) {
          throw ServerException(
            message:
                'Bid must be higher than current price of \$${currentPrice.toStringAsFixed(2)}',
          );
        }
        if (amount < currentPrice + minimumIncrement) {
          throw ServerException(
            message:
                'Minimum bid is \$${(currentPrice + minimumIncrement).toStringAsFixed(2)}',
          );
        }

        // ─── STEP 5: ATOMIC WRITE — unset old winner ───
        if (previousWinningBid != null) {
          txn.update(bidsCollection.doc(highestBidId), {
            FirestoreConstants.isWinningField: false,
          });
        }

        // ─── STEP 6: ATOMIC WRITE — create new bid ───
        txn.set(newBidRef, {
          'auctionId': auctionId,
          'bidderId': bidderId,
          'bidderName': bidderName,
          'bidderPhotoURL': bidderPhotoURL,
          'amount': amount,
          FirestoreConstants.isWinningField: true,
          'createdAt': FieldValue.serverTimestamp(),
        });

        // ─── STEP 7: ATOMIC WRITE — update auction ───
        // This is the critical atomic update. It sets:
        //   currentPrice  → the new bid amount (highest bid)
        //   highestBidId  → the new bid's document ID
        //   bidsCount     → incremented by 1
        txn.update(auctionRef, {
          FirestoreConstants.currentPriceField: amount,
          FirestoreConstants.highestBidIdField: newBidRef.id,
          'bidsCount': bidsCount + 1,
          'participantsCount': participantsCount + 1,
          'updatedAt': FieldValue.serverTimestamp(),
        });

        Logger.info(
          'Bid placed: \$$amount on auction $auctionId '
          '(previous: \$$currentPrice)',
        );

        return BidModel(
          id: newBidRef.id,
          auctionId: auctionId,
          bidderId: bidderId,
          bidderName: bidderName,
          bidderPhotoURL: bidderPhotoURL,
          amount: amount,
          isWinning: true,
          createdAt: DateTime.now(),
        );
      });
    } on ServerException {
      rethrow;
    } on FirebaseException catch (e) {
      final message = _friendlyFirestoreError(e);
      throw ServerException(message: message, code: e.code);
    } catch (e) {
      throw ServerException(message: 'Bid failed: $e');
    }
  }

  String _friendlyFirestoreError(FirebaseException e) {
    switch (e.code) {
      case 'aborted':
      case 'failed-precondition':
        return 'Someone placed a higher bid while you were bidding. Please try again.';
      case 'unavailable':
        return 'Network unstable. Please check your connection and try again.';
      case 'deadline-exceeded':
        return 'Bid timed out due to slow network. Please try again.';
      case 'resource-exhausted':
        return 'Too many concurrent bids. Please wait a moment and try again.';
      case 'permission-denied':
        return 'You don\'t have permission to place this bid.';
      default:
        return e.message ?? 'Bid failed. Please try again.';
    }
  }

  @override
  Future<BidModel?> getHighestBid(String auctionId) async {
    try {
      final result = await firestoreService.getDocuments(
        collection: FirestoreConstants.bidsCollection,
        field: FirestoreConstants.auctionIdField,
        isEqualTo: auctionId,
        orderBy: FirestoreConstants.amountField,
        descending: true,
        limit: 1,
      );
      if (result.docs.isEmpty) return null;
      return BidModel.fromFirestore(result.docs.first);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Stream<List<BidModel>> streamBidsByAuction(String auctionId) {
    return firestoreService
        .collectionStream(
          collection: FirestoreConstants.bidsCollection,
          field: FirestoreConstants.auctionIdField,
          isEqualTo: auctionId,
          orderBy: FirestoreConstants.amountField,
          descending: true,
        )
        .map((snapshot) => snapshot.docs
            .map((doc) => BidModel.fromFirestore(doc))
            .toList());
  }

  @override
  Future<List<BidModel>> getBidsByUser(String userId) async {
    try {
      final result = await firestoreService.getDocuments(
        collection: FirestoreConstants.bidsCollection,
        field: FirestoreConstants.bidderIdField,
        isEqualTo: userId,
        orderBy: FirestoreConstants.createdAtField,
        descending: true,
      );
      return result.docs
          .map((doc) => BidModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
