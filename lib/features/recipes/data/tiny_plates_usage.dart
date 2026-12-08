import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Where the user's Tiny Plates API key is kept: the Android Keystore or iOS
/// Keychain, never the database (so it is not in backups or exports).
class TinyPlatesKeyStore {
  const TinyPlatesKeyStore(this._storage);

  final FlutterSecureStorage _storage;

  static const _key = 'tiny_plates_api_key';

  Future<String?> read() async {
    final v = await _storage.read(key: _key);
    return v == null || v.trim().isEmpty ? null : v.trim();
  }

  Future<void> write(String apiKey) =>
      _storage.write(key: _key, value: apiKey.trim());

  Future<void> delete() => _storage.delete(key: _key);
}

/// Which Tiny Plates limit a 429 response hit.
enum TinyPlatesLimit {
  minute('minute_limit_reached', 'per-minute'),
  daily('daily_limit_reached', 'daily'),
  weekly('weekly_limit_reached', 'weekly');

  const TinyPlatesLimit(this.code, this.label);
  final String code;
  final String label;

  static TinyPlatesLimit? fromCode(String? code) {
    for (final l in values) {
      if (l.code == code) return l;
    }
    return null;
  }
}

/// Requests this device has sent to Tiny Plates today, and any limit the
/// server reported. Tiny Plates has no API for remaining quota, so this is
/// the app's own count; limits are per account, across all its keys and
/// devices. Days are UTC, matching when Tiny Plates resets its daily limit.
class TinyPlatesUsage {
  TinyPlatesUsage(this._prefs, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final SharedPreferences _prefs;
  final DateTime Function() _clock;

  static const _dayKey = 'tinyPlates.usage.day';
  static const _countKey = 'tinyPlates.usage.count';
  static const _blockedUntilKey = 'tinyPlates.blockedUntil';
  static const _limitKey = 'tinyPlates.limit';

  String _today() => _clock().toUtc().toIso8601String().substring(0, 10);

  /// Requests sent today (UTC).
  int get requestsToday =>
      _prefs.getString(_dayKey) == _today() ? _prefs.getInt(_countKey) ?? 0 : 0;

  Future<void> recordRequest() async {
    final today = _today();
    final count = _prefs.getString(_dayKey) == today
        ? (_prefs.getInt(_countKey) ?? 0)
        : 0;
    await _prefs.setString(_dayKey, today);
    await _prefs.setInt(_countKey, count + 1);
  }

  /// Until when the server asked us not to send requests, if that is still
  /// in the future.
  DateTime? get blockedUntil {
    final ms = _prefs.getInt(_blockedUntilKey);
    if (ms == null) return null;
    final until = DateTime.fromMillisecondsSinceEpoch(ms);
    return until.isAfter(_clock()) ? until : null;
  }

  /// The limit behind [blockedUntil].
  TinyPlatesLimit? get blockedBy => blockedUntil == null
      ? null
      : TinyPlatesLimit.fromCode(_prefs.getString(_limitKey));

  Future<void> block(TinyPlatesLimit? limit, Duration retryAfter) async {
    await _prefs.setInt(
      _blockedUntilKey,
      _clock().add(retryAfter).millisecondsSinceEpoch,
    );
    if (limit == null) {
      await _prefs.remove(_limitKey);
    } else {
      await _prefs.setString(_limitKey, limit.code);
    }
  }
}
