import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/auction_entity.dart';
import '../../data/models/auction_model.dart';
import '../constants/firestore_constants.dart';

class AuctionStatusMeta {
  final Color color;
  final Color backgroundColor;
  final IconData icon;
  final String label;

  const AuctionStatusMeta({
    required this.color,
    required this.backgroundColor,
    required this.icon,
    required this.label,
  });
}

abstract class AuctionStatusService {
  AuctionStatusMeta getMeta(AuctionStatus status);
  Stream<AuctionEntity> streamAuction(String auctionId);
  Stream<List<AuctionEntity>> streamAuctionsByStatus(AuctionStatus status);
  Stream<List<AuctionEntity>> streamActiveAuctions();
  Stream<List<AuctionEntity>> streamEndingSoonAuctions({
    int withinMinutes = 15,
  });
  Stream<List<AuctionEntity>> streamPendingAuctions();
  Stream<List<AuctionEntity>> streamEndedAuctions();
  Stream<List<AuctionEntity>> streamCompletedAuctions();
  Stream<int> streamCountByStatus(AuctionStatus status);
}
