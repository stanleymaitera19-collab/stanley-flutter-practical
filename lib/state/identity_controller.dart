import 'dart:async';

import 'package:flutter/foundation.dart';

import '../debug_flags.dart';

enum IdentityStep { intro, document, liveness, success }

enum CheckState { ready, holding, passed, failed }

/// Mocked identity check: a document photo, then three "hold the pose"
/// liveness checks. No face detection: each check passes after a timed hold,
/// unless the debug switch makes it fail.
class IdentityController extends ChangeNotifier {
  IdentityController(this._flags);

  final DebugFlags _flags;

  static const prompts = [
    'Look straight at the camera',
    'Turn your head slowly to the left',
    'Smile',
  ];

  static const _holdTicks = 50; // 50 ticks x 50 ms = 2.5 seconds
  static const _tick = Duration(milliseconds: 50);

  IdentityStep _step = IdentityStep.intro;
  String? _documentPath;
  int _checkIndex = 0;
  CheckState _checkState = CheckState.ready;
  double _progress = 0;
  Timer? _timer;
  bool _disposed = false;

  IdentityStep get step => _step;
  String? get documentPath => _documentPath;
  int get checkIndex => _checkIndex;
  CheckState get checkState => _checkState;
  double get progress => _progress;
  String get prompt => prompts[_checkIndex];

  void begin() {
    _step = IdentityStep.document;
    notifyListeners();
  }

  void setDocument(String path) {
    _documentPath = path;
    notifyListeners();
  }

  void clearDocument() {
    _documentPath = null;
    notifyListeners();
  }

  void startLiveness() {
    _step = IdentityStep.liveness;
    _checkIndex = 0;
    _checkState = CheckState.ready;
    _progress = 0;
    notifyListeners();
  }

  /// The customer "holds the pose": a timer fills the ring over 2.5 seconds.
  void startHold() {
    if (_checkState == CheckState.holding) return;
    _checkState = CheckState.holding;
    _progress = 0;
    notifyListeners();

    var ticks = 0;
    _timer?.cancel();
    _timer = Timer.periodic(_tick, (timer) {
      ticks++;
      _progress = ticks / _holdTicks;
      if (ticks >= _holdTicks) {
        timer.cancel();
        unawaited(_finishHold());
      } else {
        notifyListeners();
      }
    });
  }

  void retryCheck() {
    _checkState = CheckState.ready;
    _progress = 0;
    notifyListeners();
  }

  Future<void> _finishHold() async {
    if (_flags.failLiveness) {
      _checkState = CheckState.failed;
      _progress = 0;
      notifyListeners();
      return;
    }

    _checkState = CheckState.passed;
    _progress = 1;
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (_disposed) return;

    if (_checkIndex == prompts.length - 1) {
      _step = IdentityStep.success;
    } else {
      _checkIndex++;
      _checkState = CheckState.ready;
      _progress = 0;
    }
    notifyListeners();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}