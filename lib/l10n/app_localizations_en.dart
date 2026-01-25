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

  @override
  String get calendarTitle => 'Calendar';

  @override
  String get selectDateToView => 'Select a date to view habits';

  @override
  String get analyticsTitle => 'Analytics';

  @override
  String get habitsCompletion => 'Habits Completion';

  @override
  String get realized => 'Realized';

  @override
  String get notRealized => 'Not Realized';

  @override
  String get moodFlow => 'Mood Flow';

  @override
  String get motivationLevels => 'Motivation Levels';

  @override
  String get editHabit => 'Edit Habit';

  @override
  String get newHabit => 'New Habit';

  @override
  String get iconLabel => 'Icon';

  @override
  String get habitNameLabel => 'Habit Name';

  @override
  String get habitNameHint => 'e.g. Morning Run';

  @override
  String get descriptionLabel => 'Description (Optional)';

  @override
  String get descriptionHint => 'e.g. 5km around the park';

  @override
  String get frequencyLabel => 'Frequency:';

  @override
  String get selectDayError => 'Please select at least one day';

  @override
  String get dailyNote => 'Daily Note';

  @override
  String get tabMood => 'Mood';

  @override
  String get mon => 'Mon';

  @override
  String get tue => 'Tue';

  @override
  String get wed => 'Wed';

  @override
  String get thu => 'Thu';

  @override
  String get fri => 'Fri';

  @override
  String get sat => 'Sat';

  @override
  String get sun => 'Sun';
}
