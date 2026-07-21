import '../../models/winner_model.dart';

abstract class WinnerRemoteDataSource {
  Future<WinnerModel?> getWinnerByAuction(String auctionId);
  Stream<WinnerModel?> streamWinnerByAuction(String auctionId);
  Future<List<WinnerModel>> getWinnersByUser(String userId);
  Future<List<WinnerModel>> getWinnersBySeller(String sellerId);
}
