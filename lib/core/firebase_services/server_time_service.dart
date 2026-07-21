abstract class ServerTimeService {
  Future<void> calibrate();
  DateTime get serverNow;
  Duration get offset;
}
