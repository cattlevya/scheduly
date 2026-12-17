import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_settings.dart';

class SettingsService {
  static const _kUserName = 'user_name';
  static const _kUserNim = 'user_nim';
  static const _kUserMajor = 'user_major';
  static const _kUserSemester = 'user_semester';
  static const _kUserUniversity = 'user_university';
  static const _kCardColor = 'card_color_key';
  static const _kGeminiModel = 'gemini_model';
  static const _kReminderMins = 'default_reminder_minutes';
  static const _kNotifications = 'notifications_enabled';
  static const _kOnboardingDone = 'onboarding_done';
  static const _kTeraversaConnected = 'teraversa_connected';
  static const _kEldiruConnected = 'eldiru_connected';

  static const _kSecGeminiKey = 'gemini_api_key';
  static const _kSecMoodleToken = 'moodle_token';
  static const _kSecIcalUrl = 'eldiru_ical_url';

  final FlutterSecureStorage _secureStorage;

  SettingsService({FlutterSecureStorage? secureStorage})
      : _secureStorage = secureStorage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  Future<UserSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    String? geminiKey;
    String? moodleToken;
    String? icalUrl;
    try {
      geminiKey = await _secureStorage.read(key: _kSecGeminiKey);
      moodleToken = await _secureStorage.read(key: _kSecMoodleToken);
      icalUrl = await _secureStorage.read(key: _kSecIcalUrl);
    } catch (_) {
      // Encrypted preferences can throw on keystore rotation; treat as empty.
    }

    return UserSettings(
      userName: prefs.getString(_kUserName) ?? 'Dimas Pratama',
      userNim: prefs.getString(_kUserNim) ?? '2310101049',
      userMajor: prefs.getString(_kUserMajor) ?? 'Informatika',
      userSemester: prefs.getString(_kUserSemester) ?? '5',
      userUniversity: prefs.getString(_kUserUniversity) ?? 'Universitas Jenderal Soedirman',
      cardColorKey: prefs.getString(_kCardColor) ?? 'sky',
      geminiModel: prefs.getString(_kGeminiModel) ?? 'gemini-2.5-flash',
      defaultReminderMinutes: prefs.getInt(_kReminderMins) ?? 30,
      notificationsEnabled: prefs.getBool(_kNotifications) ?? true,
      onboardingDone: prefs.getBool(_kOnboardingDone) ?? false,
      teraversaConnected: prefs.getBool(_kTeraversaConnected) ?? false,
      eldiruConnected: prefs.getBool(_kEldiruConnected) ?? false,
      geminiApiKey: geminiKey,
      moodleToken: moodleToken,
      eldiruIcalUrl: icalUrl,
    );
  }

  Future<void> saveProfile({
    required String name,
    required String nim,
    required String major,
    required String semester,
    required String university,
    required String cardColorKey,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kUserName, name);
    await prefs.setString(_kUserNim, nim);
    await prefs.setString(_kUserMajor, major);
    await prefs.setString(_kUserSemester, semester);
    await prefs.setString(_kUserUniversity, university);
    await prefs.setString(_kCardColor, cardColorKey);
  }

  Future<void> setOnboardingDone(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kOnboardingDone, value);
  }

  Future<void> setPortalStatus({bool? teraversa, bool? eldiru}) async {
    final prefs = await SharedPreferences.getInstance();
    if (teraversa != null) await prefs.setBool(_kTeraversaConnected, teraversa);
    if (eldiru != null) await prefs.setBool(_kEldiruConnected, eldiru);
  }

  Future<void> setGeminiModel(String model) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kGeminiModel, model);
  }

  Future<void> setNotifications({bool? enabled, int? defaultMinutes}) async {
    final prefs = await SharedPreferences.getInstance();
    if (enabled != null) await prefs.setBool(_kNotifications, enabled);
    if (defaultMinutes != null) await prefs.setInt(_kReminderMins, defaultMinutes);
  }

  Future<void> saveGeminiApiKey(String key) async {
    final trimmed = key.trim();
    if (trimmed.isEmpty) {
      await _secureStorage.delete(key: _kSecGeminiKey);
    } else {
      await _secureStorage.write(key: _kSecGeminiKey, value: trimmed);
    }
  }

  Future<void> saveEldiruCredentials({String? token, String? icalUrl}) async {
    if (token != null) {
      if (token.trim().isEmpty) {
        await _secureStorage.delete(key: _kSecMoodleToken);
      } else {
        await _secureStorage.write(key: _kSecMoodleToken, value: token.trim());
      }
    }
    if (icalUrl != null) {
      if (icalUrl.trim().isEmpty) {
        await _secureStorage.delete(key: _kSecIcalUrl);
      } else {
        await _secureStorage.write(key: _kSecIcalUrl, value: icalUrl.trim());
      }
    }
  }

  Future<void> resetAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    try {
      await _secureStorage.deleteAll();
    } catch (_) {}
  }
}
