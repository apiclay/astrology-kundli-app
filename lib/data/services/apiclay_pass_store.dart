import 'dart:convert';

import 'package:apiclay/apiclay.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists short-lived ApiClay device passes locally across app restarts
/// so mobile and web users don't re-attest on every launch.
class SharedPrefsApiClayPassStore implements ApiClayPassStore {
  static const String _keyPrefix = 'astroveda_apiclay_pass_';

  @override
  Future<PassRecord?> load(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_keyPrefix$key');
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final pass = map['pass'] as String?;
      final expiresAt = map['expiresAt'] as int?;
      final deviceId = map['deviceId'] as String?;
      if (pass == null || pass.isEmpty || expiresAt == null || deviceId == null) {
        return null;
      }
      return PassRecord(
        pass: pass,
        expiresAt: expiresAt,
        deviceId: deviceId,
        attested: map['attested'] == true,
        perSecondLimit: (map['perSecondLimit'] as int?) ?? 2,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> save(String key, PassRecord record) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      '$_keyPrefix$key',
      jsonEncode({
        'pass': record.pass,
        'expiresAt': record.expiresAt,
        'deviceId': record.deviceId,
        'attested': record.attested,
        'perSecondLimit': record.perSecondLimit,
      }),
    );
  }

  @override
  Future<void> clear(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_keyPrefix$key');
  }
}
