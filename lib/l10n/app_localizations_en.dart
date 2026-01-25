// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Focus';

  @override
  String get tabToday => 'Today';

  @override
  String get tabHabits => 'My Habits';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get profileTitle => 'Profile';

  @override
  String get sectionAppSettings => 'App Settings';

  @override
  String get sectionColorTheme => 'Color Theme';

  @override
  String get sectionAppearance => 'Appearance';

  @override
  String get sectionLanguage => 'Language';

  @override
  String get system => 'System';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get dailyReminder => 'Daily Reminder';

  @override
  String get remindersDisabled => 'Reminders disabled';

  @override
  String remindMeAt(Object time) {
    return 'Remind me at $time';
  }

  @override
  String get logout => 'Sign Out';

  @override
  String get editName => 'Edit Name';

  @override
  String get changePassword => 'Change Password';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get change => 'Change';

  @override
  String get habitEdited => 'Habit updated';

  @override
  String get habitAdded => 'Habit added';

  @override
  String get todaysHabits => 'Today\'s Habits';

  @override
  String get todaysVibe => 'Today\'s Vibe';

  @override
  String get noHabitsMessage => 'No habits configured. Add one!';
}
