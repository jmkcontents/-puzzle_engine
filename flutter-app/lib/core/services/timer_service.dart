/// Countdown timer service for puzzles
import 'dart:async';

class TimerService {
  Timer? _timer;
  int _remainingSeconds = 0;
  int _totalSeconds = 0;
  bool _isRunning = false;

  final void Function(int remainingSeconds)? onTick;
  final void Function()? onComplete;
  final void Function()? onTimeUp;

  TimerService({
    this.onTick,
    this.onComplete,
    this.onTimeUp,
  });

  /// Start timer with time limit
  void start(int timeLimitSeconds) {
    if (_isRunning) {
      stop();
    }

    _totalSeconds = timeLimitSeconds;
    _remainingSeconds = timeLimitSeconds;
    _isRunning = true;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _remainingSeconds--;

      onTick?.call(_remainingSeconds);

      if (_remainingSeconds <= 0) {
        stop();
        onTimeUp?.call();
      }
    });
  }

  /// Stop timer
  void stop() {
    _timer?.cancel();
    _timer = null;
    _isRunning = false;
  }

  /// Pause timer
  void pause() {
    _timer?.cancel();
    _timer = null;
    _isRunning = false;
  }

  /// Resume timer
  void resume() {
    if (_isRunning || _remainingSeconds <= 0) return;

    _isRunning = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _remainingSeconds--;

      onTick?.call(_remainingSeconds);

      if (_remainingSeconds <= 0) {
        stop();
        onTimeUp?.call();
      }
    });
  }

  /// Complete puzzle (stops timer and returns elapsed time)
  int complete() {
    final elapsedSeconds = _totalSeconds - _remainingSeconds;
    stop();
    onComplete?.call();
    return elapsedSeconds;
  }

  /// Get remaining seconds
  int get remainingSeconds => _remainingSeconds;

  /// Get total seconds
  int get totalSeconds => _totalSeconds;

  /// Get elapsed seconds
  int get elapsedSeconds => _totalSeconds - _remainingSeconds;

  /// Get progress (0.0 to 1.0)
  double get progress {
    if (_totalSeconds == 0) return 0.0;
    return (_totalSeconds - _remainingSeconds) / _totalSeconds;
  }

  /// Check if running
  bool get isRunning => _isRunning;

  /// Check if time is up
  bool get isTimeUp => _remainingSeconds <= 0 && _totalSeconds > 0;

  /// Format time as MM:SS
  static String formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  /// Dispose timer
  void dispose() {
    stop();
  }
}
