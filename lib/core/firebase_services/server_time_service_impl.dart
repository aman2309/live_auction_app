import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/logger.dart';
import 'server_time_service.dart';

class ServerTimeServiceImpl implements ServerTimeService {
  final FirebaseFirestore _firestore;
  Duration _offset = Duration.zero;
  bool _calibrated = false;

  ServerTimeServiceImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Duration get offset => _offset;

  @override
  DateTime get serverNow => DateTime.now().add(_offset);

  @override
  Future<void> calibrate() async {
    try {
      final localBefore = DateTime.now();
      final docRef = await _firestore.collection('_calibration').add({
        'ts': FieldValue.serverTimestamp(),
      });
      final snap = await docRef.get();
      final localAfter = DateTime.now();

      await docRef.delete();

      final serverTimestamp = snap.data()?['ts'] as Timestamp?;
      if (serverTimestamp == null) return;

      final serverTime = serverTimestamp.toDate();
      final roundTrip = localAfter.difference(localBefore);
      final midpoint = localBefore.add(roundTrip ~/ 2);

      _offset = serverTime.difference(midpoint);
      _calibrated = true;

      Logger.info('Server time offset calibrated: ${_offset.inMilliseconds}ms');
    } catch (e) {
      Logger.error('Failed to calibrate server time', e);
    }
  }
}
