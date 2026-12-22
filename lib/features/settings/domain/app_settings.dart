/*
 * app_settings.dart - the user's on-device preferences.
 **/

/*
 * AppLanguage - languages the app plans to ship. Only English text
 * exists today; the choice is stored so localisation can use it.
 **/
enum AppLanguage {
  english('en', 'English'),
  french('fr', 'Français'),
  spanish('es', 'Español');

  const AppLanguage(this.code, this.label);

  final String code;
  final String label;

  /*
   * fromCode - unknown codes fall back to English.
   **/
  static AppLanguage fromCode(String? code) => AppLanguage.values.firstWhere(
    (l) => l.code == code,
    orElse: () => AppLanguage.english,
  );
}

/*
 * AppSettings - immutable; copyWith produces the next value.
 **/
class AppSettings {
  const AppSettings({
    this.pushNotifications = true,
    this.orderUpdates = true,
    this.promoEmails = false,
    this.language = AppLanguage.english,
  });

  final bool pushNotifications;
  final bool orderUpdates;
  final bool promoEmails;
  final AppLanguage language;

  AppSettings copyWith({
    bool? pushNotifications,
    bool? orderUpdates,
    bool? promoEmails,
    AppLanguage? language,
  }) {
    return AppSettings(
      pushNotifications: pushNotifications ?? this.pushNotifications,
      orderUpdates: orderUpdates ?? this.orderUpdates,
      promoEmails: promoEmails ?? this.promoEmails,
      language: language ?? this.language,
    );
  }
}
