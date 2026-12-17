class UserSettings {
  final String userName;
  final String userNim;
  final String userMajor;
  final String userSemester;
  final String userUniversity;
  final String cardColorKey;
  final String geminiModel;
  final int defaultReminderMinutes;
  final bool notificationsEnabled;
  final bool onboardingDone;
  final bool teraversaConnected;
  final bool eldiruConnected;
  final String? geminiApiKey;
  final String? moodleToken;
  final String? eldiruIcalUrl;

  const UserSettings({
    this.userName = 'Dimas Pratama',
    this.userNim = '2310101049',
    this.userMajor = 'Informatika',
    this.userSemester = '5',
    this.userUniversity = 'Universitas Jenderal Soedirman',
    this.cardColorKey = 'sky',
    this.geminiModel = 'gemini-2.5-flash',
    this.defaultReminderMinutes = 30,
    this.notificationsEnabled = true,
    this.onboardingDone = false,
    this.teraversaConnected = false,
    this.eldiruConnected = false,
    this.geminiApiKey,
    this.moodleToken,
    this.eldiruIcalUrl,
  });

  String get initials {
    final parts = userName.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  UserSettings copyWith({
    String? userName,
    String? userNim,
    String? userMajor,
    String? userSemester,
    String? userUniversity,
    String? cardColorKey,
    String? geminiModel,
    int? defaultReminderMinutes,
    bool? notificationsEnabled,
    bool? onboardingDone,
    bool? teraversaConnected,
    bool? eldiruConnected,
    String? geminiApiKey,
    String? moodleToken,
    String? eldiruIcalUrl,
  }) =>
      UserSettings(
        userName: userName ?? this.userName,
        userNim: userNim ?? this.userNim,
        userMajor: userMajor ?? this.userMajor,
        userSemester: userSemester ?? this.userSemester,
        userUniversity: userUniversity ?? this.userUniversity,
        cardColorKey: cardColorKey ?? this.cardColorKey,
        geminiModel: geminiModel ?? this.geminiModel,
        defaultReminderMinutes: defaultReminderMinutes ?? this.defaultReminderMinutes,
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
        onboardingDone: onboardingDone ?? this.onboardingDone,
        teraversaConnected: teraversaConnected ?? this.teraversaConnected,
        eldiruConnected: eldiruConnected ?? this.eldiruConnected,
        geminiApiKey: geminiApiKey ?? this.geminiApiKey,
        moodleToken: moodleToken ?? this.moodleToken,
        eldiruIcalUrl: eldiruIcalUrl ?? this.eldiruIcalUrl,
      );
}
