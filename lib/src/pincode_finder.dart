import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'pincode_data.dart';

/// Offline lookup of Indian address details by 6-digit PIN code.
///
/// Call [init] once (e.g. at app startup) before any lookup:
///
/// ```dart
/// await IndiaPincodeFinder.init();
/// final addr = IndiaPincodeFinder.pinToAddress(411001);
/// ```
class IndiaPincodeFinder {
  IndiaPincodeFinder._();

  static const String _assetKey =
      'packages/india_pincode_finder/assets/pincode.json';

  static Map<int, PincodeData>? _cache;
  static Future<void>? _loading;

  /// Whether [init] has completed and data is ready for lookups.
  static bool get isInitialized => _cache != null;

  /// Loads and parses the bundled dataset once. Idempotent and safe to call
  /// concurrently — overlapping calls share a single load.
  static Future<void> init() {
    if (_cache != null) return Future.value();
    return _loading ??= _load();
  }

  static Future<void> _load() async {
    final raw = await rootBundle.loadString(_assetKey);
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final map = <int, PincodeData>{};
    decoded.forEach((pin, value) {
      final code = int.tryParse(pin);
      if (code != null) {
        map[code] = PincodeData.fromJson(code, value as Map<String, dynamic>);
      }
    });
    _cache = map;
    _loading = null;
  }

  /// Clears the in-memory cache (testing / forced refresh).
  static void clearCache() {
    _cache = null;
    _loading = null;
  }

  static Map<int, PincodeData> get _data {
    final c = _cache;
    if (c == null) {
      throw StateError(
          'IndiaPincodeFinder.init() must be called before lookups');
    }
    return c;
  }

  static bool _isValid(int pincode) => pincode >= 100000 && pincode <= 999999;

  /// Full address record for [pincode], or `null` if invalid or not found.
  static PincodeData? pinToAddress(int pincode) {
    final data = _data;
    if (!_isValid(pincode)) return null;
    return data[pincode];
  }

  /// State name for [pincode], or `null`.
  static String? pinToState(int pincode) => pinToAddress(pincode)?.state;

  /// District name for [pincode], or `null`.
  static String? pinToDistrict(int pincode) => pinToAddress(pincode)?.district;

  /// Taluka / block name for [pincode], or `null`.
  static String? pinToTaluka(int pincode) => pinToAddress(pincode)?.block;
}
