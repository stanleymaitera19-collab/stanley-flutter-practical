import 'package:flutter/foundation.dart';

enum WalletStep { intro, code, adding, success }

/// "Apple Wallet" on iPhones, "Google Wallet" everywhere else.
String platformWalletName() =>
    defaultTargetPlatform == TargetPlatform.iOS ? 'Apple Wallet' : 'Google Wallet';

/// Mocked provisioning: any 6-digit code works except 000000.
class WalletController extends ChangeNotifier {
  WalletStep _step = WalletStep.intro;
  String? _codeError;
  bool _checking = false;
  bool _disposed = false;

  WalletStep get step => _step;
  String? get codeError => _codeError;
  bool get checking => _checking;
  String get walletName => platformWalletName();

  static bool isValidFormat(String code) => RegExp(r'^\d{6}$').hasMatch(code);

  void start() {
    _step = WalletStep.code;
    _codeError = null;
    notifyListeners();
  }

  void clearError() {
    if (_codeError != null) {
      _codeError = null;
      notifyListeners();
    }
  }

  Future<void> submitCode(String code) async {
    if (_checking) return;

    if (!isValidFormat(code)) {
      _codeError = 'Enter the 6-digit code.';
      notifyListeners();
      return;
    }

    _checking = true;
    _codeError = null;
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 900));

    if (code == '000000') {
      _checking = false;
      _codeError = "That code didn't work. Check it and try again.";
      notifyListeners();
      return;
    }

    _checking = false;
    _step = WalletStep.adding;
    notifyListeners();
    await Future<void>.delayed(const Duration(seconds: 2));

    _step = WalletStep.success;
    notifyListeners();
  }

  // The user may leave the screen while a fake delay is still running.
  // Without this guard, notifyListeners() on a disposed object would crash.
  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}