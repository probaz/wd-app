import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BiometricService {
  static final BiometricService _instance = BiometricService._internal();
  factory BiometricService() => _instance;

  BiometricService._internal();

  final LocalAuthentication _localAuth = LocalAuthentication();
  static const String _biometricEnabledKey = 'biometric_enabled';

  // Check if device supports biometrics
  Future<bool> isDeviceSupported() async {
    try {
      return await _localAuth.isDeviceSupported();
    } catch (e) {
      return false;
    }
  }

  // Check if biometrics are available (device supports + enrolled)
  Future<bool> canCheckBiometrics() async {
    try {
      return await _localAuth.canCheckBiometrics;
    } catch (e) {
      return false;
    }
  }

  // Get available biometric types
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _localAuth.getAvailableBiometrics();
    } catch (e) {
      return [];
    }
  }

  // Authenticate with biometrics
  Future<bool> authenticate({
    String reason = 'Please authenticate to access Women\'s Den',
    bool useErrorDialogs = true,
    bool stickyAuth = true,
  }) async {
    try {
      // Check if biometric is enabled in settings
      final isEnabled = await isBiometricEnabled();
      if (!isEnabled) {
        return false;
      }

      // Check if device supports biometrics
      final canAuthenticate = await canCheckBiometrics();
      if (!canAuthenticate) {
        return false;
      }

      // Authenticate
      final bool didAuthenticate = await _localAuth.authenticate(
        localizedReason: reason,
        options: AuthenticationOptions(
          useErrorDialogs: useErrorDialogs,
          stickyAuth: stickyAuth,
          biometricOnly: false, // Allow PIN/Password fallback
        ),
      );

      return didAuthenticate;
    } on PlatformException catch (e) {
      print('Biometric authentication error: ${e.message}');
      return false;
    } catch (e) {
      print('Biometric authentication error: $e');
      return false;
    }
  }

  // Quick authenticate (no fallback)
  Future<bool> authenticateBiometricOnly({
    String reason = 'Authenticate with biometrics',
  }) async {
    try {
      final isEnabled = await isBiometricEnabled();
      if (!isEnabled) return false;

      final canAuthenticate = await canCheckBiometrics();
      if (!canAuthenticate) return false;

      final bool didAuthenticate = await _localAuth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          useErrorDialogs: false,
          stickyAuth: false,
          biometricOnly: true, // Biometrics only, no fallback
        ),
      );

      return didAuthenticate;
    } catch (e) {
      return false;
    }
  }

  // Check if biometric is enabled in app settings
  Future<bool> isBiometricEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_biometricEnabledKey) ?? false;
  }

  // Enable biometric authentication
  Future<void> enableBiometric() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_biometricEnabledKey, true);
  }

  // Disable biometric authentication
  Future<void> disableBiometric() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_biometricEnabledKey, false);
  }

  // Toggle biometric authentication
  Future<bool> toggleBiometric() async {
    final isEnabled = await isBiometricEnabled();
    if (isEnabled) {
      await disableBiometric();
      return false;
    } else {
      // Verify biometric before enabling
      final authenticated = await authenticate(
        reason: 'Authenticate to enable biometric login',
      );

      if (authenticated) {
        await enableBiometric();
        return true;
      }
      return false;
    }
  }

  // Get biometric type name for display
  Future<String> getBiometricTypeName() async {
    final availableBiometrics = await getAvailableBiometrics();

    if (availableBiometrics.isEmpty) {
      return 'Biometric';
    }

    if (availableBiometrics.contains(BiometricType.face)) {
      return 'Face ID';
    } else if (availableBiometrics.contains(BiometricType.fingerprint)) {
      return 'Fingerprint';
    } else if (availableBiometrics.contains(BiometricType.iris)) {
      return 'Iris';
    } else {
      return 'Biometric';
    }
  }

  // Check if biometric setup is complete
  Future<BiometricSetupStatus> checkSetupStatus() async {
    final isSupported = await isDeviceSupported();
    if (!isSupported) {
      return BiometricSetupStatus.notSupported;
    }

    final canCheck = await canCheckBiometrics();
    if (!canCheck) {
      return BiometricSetupStatus.notEnrolled;
    }

    final availableBiometrics = await getAvailableBiometrics();
    if (availableBiometrics.isEmpty) {
      return BiometricSetupStatus.notEnrolled;
    }

    final isEnabled = await isBiometricEnabled();
    if (!isEnabled) {
      return BiometricSetupStatus.notEnabled;
    }

    return BiometricSetupStatus.ready;
  }

  // Stop authentication (if sticky)
  Future<void> stopAuthentication() async {
    try {
      await _localAuth.stopAuthentication();
    } catch (e) {
      // Ignore errors
    }
  }
}

enum BiometricSetupStatus {
  notSupported,
  notEnrolled,
  notEnabled,
  ready,
}
