import 'package:cloud_firestore/cloud_firestore.dart';
import 'firestore_service.dart';
import '../constants/app_constants.dart';
import '../constants/firestore_constants.dart';
import '../errors/exceptions/app_exceptions.dart';
import '../utils/logger.dart';

class FirestoreServiceImpl implements FirestoreService {
  final FirebaseFirestore _firestore;

  FirestoreServiceImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<void> configureOfflinePersistence() async {
    try {
      _firestore.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );
      Logger.info('Firestore offline persistence enabled');
    } catch (e) {
      Logger.error('Failed to configure Firestore offline persistence', e);
    }
  }

  @override
  Future<DocumentReference> addDocument({
    required String collection,
    required Map<String, dynamic> data,
  }) async {
    try {
      return await _firestore.collection(collection).add({
        ...data,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw ServerException(
        message: e.message ?? 'Failed to add document',
        code: e.code,
      );
    } catch (e) {
      throw ServerException(message: 'Failed to add document: $e');
    }
  }

  @override
  Future<void> setDocument({
    required String collection,
    required String docId,
    required Map<String, dynamic> data,
  }) async {
    try {
      await _firestore.collection(collection).doc(docId).set(
        {
          ...data,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } on FirebaseException catch (e) {
      throw ServerException(
        message: e.message ?? 'Failed to set document',
        code: e.code,
      );
    } catch (e) {
      throw ServerException(message: 'Failed to set document: $e');
    }
  }

  @override
  Future<void> updateDocument({
    required String collection,
    required String docId,
    required Map<String, dynamic> data,
  }) async {
    try {
      await _firestore.collection(collection).doc(docId).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw ServerException(
        message: e.message ?? 'Failed to update document',
        code: e.code,
      );
    } catch (e) {
      throw ServerException(message: 'Failed to update document: $e');
    }
  }

  @override
  Future<void> deleteDocument({
    required String collection,
    required String docId,
  }) async {
    try {
      await _firestore.collection(collection).doc(docId).delete();
    } on FirebaseException catch (e) {
      throw ServerException(
        message: e.message ?? 'Failed to delete document',
        code: e.code,
      );
    } catch (e) {
      throw ServerException(message: 'Failed to delete document: $e');
    }
  }

  @override
  Future<DocumentSnapshot> getDocument({
    required String collection,
    required String docId,
  }) async {
    try {
      return await _firestore.collection(collection).doc(docId).get(
        const GetOptions(source: Source.serverAndCache),
      );
    } on FirebaseException catch (e) {
      throw ServerException(
        message: e.message ?? 'Failed to get document',
        code: e.code,
      );
    } catch (e) {
      throw ServerException(message: 'Failed to get document: $e');
    }
  }

  @override
  Future<QuerySnapshot> getDocuments({
    required String collection,
    String? field,
    dynamic isEqualTo,
    String? orderBy,
    bool descending = false,
    int? limit,
    DocumentSnapshot? startAfter,
    List<String>? selectFields,
    String? titleQuery,
    double? minPrice,
    double? maxPrice,
    String? category,
  }) async {
    try {
      Query query = _firestore.collection(collection);
      if (field != null && isEqualTo != null) {
        query = query.where(field, isEqualTo: isEqualTo);
      }
      if (titleQuery != null && titleQuery.isNotEmpty) {
        final upper = titleQuery.substring(0, 1).toUpperCase() +
            titleQuery.substring(1);
        query = query.where(
          FirestoreConstants.titleField,
          isGreaterThanOrEqualTo: titleQuery,
        );
        query = query.where(
          FirestoreConstants.titleField,
          isLessThanOrEqualTo: '$upper\uf8ff',
        );
      }
      if (category != null) {
        query = query.where(FirestoreConstants.categoryField, isEqualTo: category);
      }
      if (minPrice != null) {
        query = query.where(
          FirestoreConstants.currentPriceField,
          isGreaterThanOrEqualTo: minPrice,
        );
      }
      if (maxPrice != null) {
        query = query.where(
          FirestoreConstants.currentPriceField,
          isLessThanOrEqualTo: maxPrice,
        );
      }
      if (orderBy != null) {
        query = query.orderBy(orderBy, descending: descending);
      }
      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }
      if (limit != null) {
        query = query.limit(limit);
      }
      return await query.get(
        const GetOptions(source: Source.serverAndCache),
      );
    } on FirebaseException catch (e) {
      throw ServerException(
        message: e.message ?? 'Failed to get documents',
        code: e.code,
      );
    } catch (e) {
      throw ServerException(message: 'Failed to get documents: $e');
    }
  }

  @override
  Future<int> countDocuments({
    required String collection,
    String? field,
    dynamic isEqualTo,
    String? secondField,
    dynamic isEqualTo2,
  }) async {
    try {
      Query query = _firestore.collection(collection);
      if (field != null && isEqualTo != null) {
        query = query.where(field, isEqualTo: isEqualTo);
      }
      if (secondField != null && isEqualTo2 != null) {
        query = query.where(secondField, isEqualTo: isEqualTo2);
      }
      final snapshot = await query.count().get();
      return snapshot.count ?? 0;
    } on FirebaseException catch (e) {
      throw ServerException(
        message: e.message ?? 'Failed to count documents',
        code: e.code,
      );
    } catch (e) {
      throw ServerException(message: 'Failed to count documents: $e');
    }
  }

  @override
  Stream<DocumentSnapshot> documentStream({
    required String collection,
    required String docId,
  }) {
    return _firestore.collection(collection).doc(docId).snapshots();
  }

  @override
  Stream<QuerySnapshot> collectionStream({
    required String collection,
    String? field,
    dynamic isEqualTo,
    String? orderBy,
    bool descending = false,
    int? limit,
    List<String>? selectFields,
    double? minPrice,
    double? maxPrice,
    String? category,
  }) {
    Query query = _firestore.collection(collection);
    if (field != null && isEqualTo != null) {
      query = query.where(field, isEqualTo: isEqualTo);
    }
    if (category != null) {
      query = query.where(FirestoreConstants.categoryField, isEqualTo: category);
    }
    if (minPrice != null) {
      query = query.where(
        FirestoreConstants.currentPriceField,
        isGreaterThanOrEqualTo: minPrice,
      );
    }
    if (maxPrice != null) {
      query = query.where(
        FirestoreConstants.currentPriceField,
        isLessThanOrEqualTo: maxPrice,
      );
    }
    if (orderBy != null) {
      query = query.orderBy(orderBy,descending: descending);
    }
    if (limit != null) {
      query = query.limit(limit);
    }
    return query.snapshots();
  }

  @override
  Future<T> runTransaction<T>(
    Future<T> Function(Transaction txn) action,
  ) async {
    return await _firestore.runTransaction(
      action,
      timeout: AppConstants.transactionTimeout,
      maxAttempts: AppConstants.transactionMaxAttempts,
    );
  }

  @override
  WriteBatch batch() {
    return _firestore.batch();
  }

  @override
  Future<void> commitBatch(WriteBatch batch) async {
    try {
      await batch.commit();
    } on FirebaseException catch (e) {
      throw ServerException(
        message: e.message ?? 'Failed to commit batch',
        code: e.code,
      );
    } catch (e) {
      throw ServerException(message: 'Failed to commit batch: $e');
    }
  }

  @override
  DocumentReference getDocumentRef(String collection, [String? docId]) {
    if (docId != null) {
      return _firestore.collection(collection).doc(docId);
    }
    return _firestore.collection(collection).doc();
  }
}
