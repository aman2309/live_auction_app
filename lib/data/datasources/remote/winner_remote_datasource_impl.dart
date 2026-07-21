import 'package:cloud_firestore/cloud_firestore.dart';
import 'winner_remote_datasource.dart';
import '../../models/winner_model.dart';
import '../../../core/firebase_services/firestore_service.dart';
import '../../../core/constants/firestore_constants.dart';
import '../../../core/errors/exceptions/app_exceptions.dart';

class WinnerRemoteDataSourceImpl implements WinnerRemoteDataSource {
  final FirestoreService firestoreService;

  WinnerRemoteDataSourceImpl({required this.firestoreService});

  @override
  Future<WinnerModel?> getWinnerByAuction(String auctionId) async {
    try {
      final result = await firestoreService.getDocuments(
        collection: FirestoreConstants.winnersCollection,
        field: FirestoreConstants.auctionIdField,
        isEqualTo: auctionId,
        limit: 1,
      );
      if (result.docs.isEmpty) return null;
      return WinnerModel.fromFirestore(result.docs.first);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Stream<WinnerModel?> streamWinnerByAuction(String auctionId) {
    return firestoreService
        .collectionStream(
          collection: FirestoreConstants.winnersCollection,
          field: FirestoreConstants.auctionIdField,
          isEqualTo: auctionId,
          limit: 1,
        )
        .map((snapshot) {
      if (snapshot.docs.isEmpty) return null;
      return WinnerModel.fromFirestore(snapshot.docs.first);
    });
  }

  @override
  Future<List<WinnerModel>> getWinnersByUser(String userId) async {
    try {
      final result = await firestoreService.getDocuments(
        collection: FirestoreConstants.winnersCollection,
        field: FirestoreConstants.winnerIdField,
        isEqualTo: userId,
        orderBy: FirestoreConstants.createdAtField,
        descending: true,
      );
      return result.docs
          .map((doc) => WinnerModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<List<WinnerModel>> getWinnersBySeller(String sellerId) async {
    try {
      final result = await firestoreService.getDocuments(
        collection: FirestoreConstants.winnersCollection,
        field: FirestoreConstants.sellerIdField,
        isEqualTo: sellerId,
        orderBy: FirestoreConstants.createdAtField,
        descending: true,
      );
      return result.docs
          .map((doc) => WinnerModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
