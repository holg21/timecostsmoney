// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Focus';

  @override
  String get tabToday => 'Aujourd\'hui';

  @override
  String get tabHabits => 'Mes Habitudes';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get profileTitle => 'Profil';

  @override
  String get sectionAppSettings => 'Paramètres de l\'application';

  @override
  String get sectionColorTheme => 'Thème couleur';

  @override
  String get sectionAppearance => 'Apparence';

  @override
  String get sectionLanguage => 'Langue';

  @override
  String get system => 'Système';

  @override
  String get light => 'Clair';

  @override
  String get dark => 'Sombre';

  @override
  String get dailyReminder => 'Rappel quotidien';

  @override
  String get remindersDisabled => 'Rappels désactivés';

  @override
  String remindMeAt(Object time) {
    return 'Rappel à $time';
  }

  @override
  String get logout => 'Se déconnecter';

  @override
  String get editName => 'Modifier le nom';

  @override
  String get changePassword => 'Changer le mot de passe';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get change => 'Changer';

  @override
  String get habitEdited => 'Habitude mise à jour';

  @override
  String get habitAdded => 'Habitude ajoutée';

  @override
  String get todaysHabits => 'Habitudes du jour';

  @override
  String get todaysVibe => 'L\'ambiance du jour';

  @override
  String get noHabitsMessage => 'Aucune habitude configurée. Ajoutez-en une !';
}
