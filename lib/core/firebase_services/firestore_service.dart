import 'package:cloud_firestore/cloud_firestore.dart';

abstract class FirestoreService {
  Future<void> configureOfflinePersistence();
  Future<DocumentReference> addDocument({
    required String collection,
    required Map<String, dynamic> data,
  });
  Future<void> setDocument({
    required String collection,
    required String docId,
    required Map<String, dynamic> data,
  });
  Future<void> updateDocument({
    required String collection,
    required String docId,
    required Map<String, dynamic> data,
  });
  Future<void> deleteDocument({
    required String collection,
    required String docId,
  });
  Future<DocumentSnapshot> getDocument({
    required String collection,
    required String docId,
  });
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
  });
  Future<int> countDocuments({
    required String collection,
    String? field,
    dynamic isEqualTo,
    String? secondField,
    dynamic isEqualTo2,
  });
  Stream<DocumentSnapshot> documentStream({
    required String collection,
    required String docId,
  });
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
  });
  Future<T> runTransaction<T>(
    Future<T> Function(Transaction txn) action,
  );
  WriteBatch batch();
  Future<void> commitBatch(WriteBatch batch);
  DocumentReference getDocumentRef(String collection, [String? docId]);
}
