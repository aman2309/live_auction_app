import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/auction_entity.dart';
import '../../data/models/auction_model.dart';
import '../constants/firestore_constants.dart';
import '../firebase_services/server_time_service.dart';
import 'auction_status_service.dart';

class AuctionStatusServiceImpl implements AuctionStatusService {
  final FirebaseFirestore _firestore;
  final ServerTimeService _serverTimeService;

  AuctionStatusServiceImpl({
    required FirebaseFirestore firestore,
    required ServerTimeService serverTimeService,
  })  : _firestore = firestore,
        _serverTimeService = serverTimeService;

  static const Map<AuctionStatus, AuctionStatusMeta> _meta = {
    AuctionStatus.pending: AuctionStatusMeta(
      color: Colors.white,
      backgroundColor: Color(0xFFF57C00),
      icon: Icons.schedule,
      label: 'Upcoming',
    ),
    AuctionStatus.active: AuctionStatusMeta(
      color: Colors.white,
      backgroundColor: Color(0xFF2E7D32),
      icon: Icons.live_tv,
      label: 'Live',
    ),
    AuctionStatus.ended: AuctionStatusMeta(
      color: Colors.white,
      backgroundColor: Color(0xFF616161),
      icon: Icons.stop_circle_outlined,
      label: 'Ended',
    ),
    AuctionStatus.completed: AuctionStatusMeta(
      color: Colors.white,
      backgroundColor: Color(0xFF1565C0),
      icon: Icons.check_circle_outline,
      label: 'Completed',
    ),
    AuctionStatus.cancelled: AuctionStatusMeta(
      color: Colors.white,
      backgroundColor: Color(0xFFC62828),
      icon: Icons.cancel_outlined,
      label: 'Cancelled',
    ),
  };

  @override
  AuctionStatusMeta getMeta(AuctionStatus status) {
    return _meta[status] ?? _meta[AuctionStatus.pending]!;
  }

  @override
  Stream<AuctionEntity> streamAuction(String auctionId) {
    return _firestore
        .collection(FirestoreConstants.auctionsCollection)
        .doc(auctionId)
        .snapshots()
        .map((doc) => AuctionModel.fromFirestore(doc));
  }

  @override
  Stream<List<AuctionEntity>> streamAuctionsByStatus(AuctionStatus status) {
    return _firestore
        .collection(FirestoreConstants.auctionsCollection)
        .where(FirestoreConstants.statusField, isEqualTo: status.dbValue)
        .orderBy(FirestoreConstants.createdAtField, descending: true)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((doc) => AuctionModel.fromFirestore(doc)).toList(),
        );
  }

  @override
  Stream<List<AuctionEntity>> streamActiveAuctions() {
    return streamAuctionsByStatus(AuctionStatus.active);
  }

  @override
  Stream<List<AuctionEntity>> streamPendingAuctions() {
    return streamAuctionsByStatus(AuctionStatus.pending);
  }

  @override
  Stream<List<AuctionEntity>> streamEndedAuctions() {
    return streamAuctionsByStatus(AuctionStatus.ended);
  }

  @override
  Stream<List<AuctionEntity>> streamCompletedAuctions() {
    return streamAuctionsByStatus(AuctionStatus.completed);
  }

  @override
  Stream<List<AuctionEntity>> streamEndingSoonAuctions({
    int withinMinutes = 15,
  }) {
    final now = _serverTimeService.serverNow;
    final cutoff = now.add(Duration(minutes: withinMinutes));

    return _firestore
        .collection(FirestoreConstants.auctionsCollection)
        .where(FirestoreConstants.statusField, isEqualTo: 'active')
        .where('endTime', isGreaterThan: Timestamp.fromDate(now))
        .where('endTime', isLessThanOrEqualTo: Timestamp.fromDate(cutoff))
        .orderBy('endTime', descending: false)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((doc) => AuctionModel.fromFirestore(doc)).toList(),
        );
  }

  @override
  Stream<int> streamCountByStatus(AuctionStatus status) {
    return _firestore
        .collection(FirestoreConstants.auctionsCollection)
        .where(FirestoreConstants.statusField, isEqualTo: status.dbValue)
        .snapshots()
        .map((snap) => snap.size);
  }
}
