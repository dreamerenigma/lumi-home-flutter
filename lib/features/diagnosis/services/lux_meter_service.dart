import 'dart:async';
import 'package:ambient_light/ambient_light.dart';

class LuxMeterService {
  final AmbientLight _ambientLight = AmbientLight(frontCamera: true);
  final StreamController<double> _luxController = StreamController<double>.broadcast();
  StreamSubscription<double>? _sensorSubscription;
  Stream<double> get luxStream => _luxController.stream;
  bool _isRunning = false;
  bool _isDisposed = false;

  Future<bool> start() async {
    if (_isDisposed) {
      throw StateError('LuxMeterService has already been disposed');
    }

    if (_isRunning) return true;

    try {
      _sensorSubscription = _ambientLight.ambientLightStream.listen(
        _addLuxValue,
        onError: (Object error, StackTrace stackTrace) {
          if (!_luxController.isClosed) {
            _luxController.addError(error, stackTrace);
          }
        },
      );

      final initialValue = await _ambientLight.currentAmbientLight();

      if (initialValue == null) {
        await stop();
        return false;
      }

      _addLuxValue(initialValue);
      _isRunning = true;

      return true;
    } catch (_) {
      await stop();
      rethrow;
    }
  }

  void _addLuxValue(double value) {
    if (_luxController.isClosed) return;

    if (!value.isFinite || value < 0) return;

    _luxController.add(value);
  }

  Future<void> stop() async {
    await _sensorSubscription?.cancel();
    _sensorSubscription = null;
    _isRunning = false;
  }

  Future<void> dispose() async {
    if (_isDisposed) return;

    await stop();

    _isDisposed = true;
    await _luxController.close();
  }
}
