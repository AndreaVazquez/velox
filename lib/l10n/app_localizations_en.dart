// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Velox';

  @override
  String get navToday => 'Today';

  @override
  String get navLessons => 'Lessons';

  @override
  String get navPractice => 'Practice';

  @override
  String get navProgress => 'Progress';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get homeForToday => 'For today';

  @override
  String get homeReviewDue => 'Review due';

  @override
  String homeReviewDueOne(String title) {
    return '$title is due today';
  }

  @override
  String dueTodayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count techniques are due today',
      one: '1 technique is due today',
    );
    return '$_temp0';
  }

  @override
  String sprintRowTitle(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes-minute timed drill',
      one: '1-minute timed drill',
    );
    return '$_temp0';
  }

  @override
  String bestScore(int score) {
    return 'Best $score';
  }

  @override
  String get noBestScore => 'No best score yet';

  @override
  String get todayCorrect => 'correct today';

  @override
  String get goalReached => 'Goal reached';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days in a row',
      one: 'day in a row',
    );
    return '$_temp0';
  }

  @override
  String get nextLesson => 'Next lesson';

  @override
  String moduleLabel(int number, String title) {
    return 'Module $number · $title';
  }

  @override
  String get continueLesson => 'Continue the lesson';

  @override
  String get startLesson => 'Start the lesson';

  @override
  String get trickOfTheDay => 'Trick of the day';

  @override
  String trickOfTheDayLabel(String title) {
    return 'Trick of the day: $title';
  }

  @override
  String lessonsSummary(int techniques, int modules) {
    return '$techniques techniques · $modules modules';
  }

  @override
  String get close => 'Close';

  @override
  String get back => 'Back';

  @override
  String get practiceAction => 'Practice';

  @override
  String pageOf(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get lessonShowFirstStep => 'Show the first step';

  @override
  String get lessonNextStep => 'Next step';

  @override
  String get lessonNextExample => 'Next example';

  @override
  String get continueAction => 'Continue';

  @override
  String startLevel(int level) {
    return 'Start level $level';
  }

  @override
  String get sources => 'Sources';

  @override
  String get theRule => 'The rule';

  @override
  String get rulePageNext => 'Next, two examples worked step by step.';

  @override
  String exampleOf(int index, int total) {
    return 'Example $index of $total';
  }

  @override
  String get allSteps => 'All the steps';

  @override
  String get boardTry => 'Try it in your head.';

  @override
  String get boardThen => 'Then go through the steps one at a time.';

  @override
  String stepOf(int number, int total) {
    return 'Step $number of $total';
  }

  @override
  String get noStepsShown => 'No steps shown';

  @override
  String get whyItWorks => 'Why it works';

  @override
  String get tip => 'Tip';

  @override
  String get chooseLevel => 'Choose a level';

  @override
  String get chooseLevelInfo =>
      'Ten exercises per level. Get eight right without hints to earn a star.';

  @override
  String levelN(int level) {
    return 'Level $level';
  }

  @override
  String levelLabel(int level, String name) {
    return 'Level $level, $name';
  }

  @override
  String get levelUpNext => 'Up next';

  @override
  String levelPace(String seconds) {
    return 'Fluent pace: $seconds per exercise';
  }

  @override
  String levelBest(String accuracy, String time) {
    return 'Best: $accuracy · $time average';
  }

  @override
  String get noTechniquesYet => 'There are no techniques to practice yet.';

  @override
  String get leaveSessionTitle => 'Leave this session?';

  @override
  String get leaveSessionBody =>
      'Your answers from this session won\'t be saved.';

  @override
  String get keepGoing => 'Keep going';

  @override
  String get leave => 'Leave';

  @override
  String progressLesson(int level, int current, int total) {
    return 'Level $level · $current of $total';
  }

  @override
  String progressReview(int current, int total) {
    return 'Review · $current of $total';
  }

  @override
  String progressCustom(int current, int total) {
    return 'Practice · $current of $total';
  }

  @override
  String get hint => 'Hint';

  @override
  String hintCount(int shown, int total) {
    return 'Hint $shown/$total';
  }

  @override
  String get check => 'Check';

  @override
  String get solution => 'Solution';

  @override
  String exercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercises',
      one: '1 exercise',
    );
    return '$_temp0';
  }

  @override
  String get reviewComplete => 'Review complete';

  @override
  String get practiceComplete => 'Practice complete';

  @override
  String get levelPassed => 'Level passed';

  @override
  String get wellDone => 'Well done';

  @override
  String get almostThere => 'Almost there';

  @override
  String get timeToReview => 'Time to review';

  @override
  String resultsLessonSubtitle(String title, int level) {
    return '$title · Level $level';
  }

  @override
  String resultsMixSubtitle(String exercises, int techniques) {
    String _temp0 = intl.Intl.pluralLogic(
      techniques,
      locale: localeName,
      other: '$techniques techniques',
      one: '1 technique',
    );
    return '$exercises from $_temp0';
  }

  @override
  String get reviewMessageGood =>
      'What went well will come back in a few days; what was hard will come back sooner.';

  @override
  String get reviewMessageWeak =>
      'The techniques you missed most will come back soon in your reviews.';

  @override
  String get notPassedMessage =>
      'You need eight correct answers without hints. Review the lesson or try again.';

  @override
  String paceGood(String seconds) {
    return 'And at a good pace: under $seconds per exercise.';
  }

  @override
  String paceNext(String seconds) {
    return 'Next goal: get under $seconds per exercise.';
  }

  @override
  String starEarned(String pace) {
    return 'You earn a star. $pace';
  }

  @override
  String get toReview => 'To review';

  @override
  String get done => 'Done';

  @override
  String get anotherRound => 'Another round';

  @override
  String get nextLevel => 'Next level';

  @override
  String repeatLevel(int level) {
    return 'Repeat level $level';
  }

  @override
  String get tryAgain => 'Try again';

  @override
  String get reviewLesson => 'Review the lesson';

  @override
  String starsOf(int count, int total) {
    return '$count of $total stars';
  }

  @override
  String get statNoHints => 'without hints';

  @override
  String get statAverageTime => 'average time';

  @override
  String get statBestStreak => 'best streak';

  @override
  String hintedExtra(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more correct with hints',
      one: 'One more correct with a hint',
    );
    return '$_temp0';
  }

  @override
  String seeSolutionOf(String question) {
    return 'See the solution to $question';
  }

  @override
  String get noAnswer => 'No answer';

  @override
  String youAnswered(String answer) {
    return 'You answered $answer';
  }

  @override
  String get leaveSprintTitle => 'Leave this round?';

  @override
  String get leaveSprintBody =>
      'This round won\'t count toward your best score.';

  @override
  String get skip => 'Skip';

  @override
  String sprintEyebrow(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return 'Timed drill · $_temp0';
  }

  @override
  String get getReady => 'Get ready';

  @override
  String get autoCheck => 'Each answer is checked as you type it.';

  @override
  String sprintHeader(String summary) {
    return 'Timed drill · $summary';
  }

  @override
  String correctWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'correct',
      one: 'correct',
    );
    return '$_temp0';
  }

  @override
  String get firstBest => 'First best score';

  @override
  String newBest(int previous) {
    return 'New best score (was $previous)';
  }

  @override
  String bestColon(int score) {
    return 'Best score: $score';
  }

  @override
  String get perMinute => 'per minute';

  @override
  String skippedWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'skipped',
      one: 'skipped',
    );
    return '$_temp0';
  }

  @override
  String get again => 'Again';

  @override
  String get none => 'None';

  @override
  String get all => 'All';

  @override
  String get freePractice => 'Free practice';

  @override
  String get freePracticeInfo =>
      'Exercises from the techniques you choose are mixed together.';

  @override
  String get myLevel => 'My level';

  @override
  String get chooseAtLeastOne => 'Choose at least one technique';

  @override
  String startWithTechniques(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count techniques',
      one: '1 technique',
    );
    return 'Start · $_temp0';
  }

  @override
  String get review => 'Review';

  @override
  String get reviewUpToDate => 'All caught up. You can do one early';

  @override
  String get reviewLocked => 'Unlocks after your first lesson';

  @override
  String get freePracticeSubtitle => 'Choose techniques and level';

  @override
  String get sprintTitle => 'Timed drill';

  @override
  String get sprintInfo =>
      'Arithmetic or techniques against the clock, with no hints.';

  @override
  String get operations => 'Operations';

  @override
  String get level => 'Level';

  @override
  String get time => 'Time';

  @override
  String minutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String get start => 'Start';

  @override
  String get settings => 'Settings';

  @override
  String get activity => 'Activity';

  @override
  String lastWeeks(int weeks) {
    return 'Last $weeks weeks';
  }

  @override
  String get techniques => 'Techniques';

  @override
  String get starsAndNextReview => 'Stars and next review';

  @override
  String get streak => 'Streak';

  @override
  String bestStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return 'Best: $_temp0';
  }

  @override
  String get correctTotal => 'Correct';

  @override
  String outOfExercises(String count) {
    return 'out of $count exercises';
  }

  @override
  String get accuracy => 'Accuracy';

  @override
  String get withOrWithoutHints => 'with or without hints';

  @override
  String get averageTime => 'Average time';

  @override
  String get perCorrectAnswer => 'per correct answer';

  @override
  String sprintChartSubtitle(String summary) {
    return 'Correct answers per round · $summary';
  }

  @override
  String get sprintChartEmpty =>
      'Play your first round to start measuring your speed.';

  @override
  String get sprintChartOneMore =>
      'One more round with the same settings and your progress will show here.';

  @override
  String get notPracticed => 'Not practiced yet';

  @override
  String get reviewToday => 'review today';

  @override
  String get reviewTomorrow => 'review tomorrow';

  @override
  String reviewInDays(int days) {
    return 'review in $days days';
  }

  @override
  String get eraseTitle => 'Erase all progress?';

  @override
  String get eraseBody =>
      'Your stars, scheduled reviews, streaks and best scores will be deleted. This cannot be undone.';

  @override
  String get cancel => 'Cancel';

  @override
  String get erase => 'Erase';

  @override
  String get progressErased => 'Progress erased';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get dailyGoal => 'Daily goal';

  @override
  String get dailyGoalInfo => 'Correct answers you aim for each day.';

  @override
  String get reminder => 'Notifications';

  @override
  String get dailyReminder => 'Daily reminder';

  @override
  String reminderOn(String time) {
    return 'At $time, if you haven\'t practiced that day';
  }

  @override
  String get reminderOff => 'One notification a day to keep your streak going';

  @override
  String get reminderTime => 'Time';

  @override
  String get notificationsBlocked =>
      'Notifications for Velox are turned off. You can turn them on in your system settings.';

  @override
  String get vibration => 'Vibration';

  @override
  String get vibrationInfo => 'On key presses and on right or wrong answers';

  @override
  String get about => 'About';

  @override
  String get sourcesAndCredits => 'Sources and credits';

  @override
  String get licenses => 'Licenses';

  @override
  String get licensesInfo =>
      'Open-source code and the Inter typeface (SIL Open Font License)';

  @override
  String get eraseProgress => 'Erase progress';

  @override
  String get sourcesIntro =>
      'Each lesson lists its sources on its first page; this page collects them all. The methods were rewritten and checked one by one, and the exercises are generated by the app itself.';

  @override
  String get videos => 'Videos';

  @override
  String get booksAndResearch => 'Books and research';

  @override
  String get websitesAndMaterials => 'Websites and teaching materials';

  @override
  String heatmapLabel(int weeks, int days) {
    return 'Activity over the last $weeks weeks: $days days with correct answers';
  }

  @override
  String get less => 'Less';

  @override
  String get more => 'More';

  @override
  String get tapADay => 'Tap a day';

  @override
  String get noPractice => 'No practice';

  @override
  String correctAnswers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count correct answers',
      one: '1 correct answer',
    );
    return '$_temp0';
  }

  @override
  String trendLabel(int rounds, int last, int best) {
    return 'Results over $rounds rounds. Last: $last correct. Best: $best.';
  }

  @override
  String get inLastRound => 'in the last round';

  @override
  String correctOn(String date) {
    return 'correct · $date';
  }

  @override
  String get emptyAnswer => 'No answer yet';

  @override
  String yourAnswer(String text) {
    return 'Your answer: $text';
  }

  @override
  String get correctAnswer => 'Correct answer';

  @override
  String get correct => 'Correct';

  @override
  String get deleteKey => 'Delete';

  @override
  String get decimalKey => 'Decimal point';

  @override
  String get reminderChannel => 'Reminders';

  @override
  String get reminderChannelInfo => 'A daily reminder to practice';

  @override
  String get reminderTitle1 => 'Time to practice';

  @override
  String get reminderBody1 =>
      'Ten mental math exercises take about two minutes.';

  @override
  String get reminderTitle2 => 'A quick timed drill?';

  @override
  String get reminderBody2 => 'One minute of arithmetic to stay quick.';

  @override
  String get reminderTitle3 => 'Your reviews are waiting';

  @override
  String get reminderBody3 => 'Spaced reviews help the techniques stick.';

  @override
  String get placementTitle => 'Placement test';

  @override
  String get placementRowSubtitle =>
      'A few minutes to skip what you already know';

  @override
  String get placementLink => 'Take the placement test';

  @override
  String get placementIntro =>
      'One question per technique, with no hints. If you answer correctly and without hesitating, the technique counts as known: you can skip its lesson and it goes into your reviews.';

  @override
  String get placementIntroSkip =>
      'If you don\'t know a technique, tap “I don\'t know” and move on. After two misses in a row within a module, the test moves on to the next one.';

  @override
  String placementMaxQuestions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'At most $count questions.',
      one: 'At most 1 question.',
    );
    return '$_temp0';
  }

  @override
  String get placementNoneLeft =>
      'You have already passed or placed out of every technique, so there is nothing left to test.';

  @override
  String get dontKnow => 'I don\'t know';

  @override
  String get leavePlacementTitle => 'Leave the test?';

  @override
  String get leavePlacementBody => 'No results will be saved.';

  @override
  String get placementResultTitle => 'Your starting point';

  @override
  String placementKnownLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'techniques you already know',
      one: 'technique you already know',
    );
    return '$_temp0';
  }

  @override
  String placementStartAt(String title) {
    return 'You\'ll start with “$title”. The techniques you know go into your reviews, and their lessons are still there.';
  }

  @override
  String placementStartFromScratch(String title) {
    return 'You\'ll start from the beginning, with “$title”.';
  }

  @override
  String get placementAllKnown =>
      'You know every technique you were asked about. Reviews will keep them fresh.';

  @override
  String get statusKnown => 'Known';

  @override
  String get statusSlow => 'Right, but slow';

  @override
  String get statusMissed => 'To learn';

  @override
  String get statusNotAsked => 'Not asked';

  @override
  String get placedBadge => 'Placed out in the placement test';

  @override
  String get sprintType => 'Type';

  @override
  String get kindBasic => 'Arithmetic';

  @override
  String get whichTechniques => 'Which techniques';

  @override
  String get sourcePracticed => 'The ones I\'ve practiced';

  @override
  String get sourceNote =>
      'Each technique comes up at the level you already handle.';

  @override
  String get sourcePracticedEmpty =>
      'You haven\'t practiced any technique yet, so the drill uses module 1.';

  @override
  String get sprintSkippedRow => 'Skipped';

  @override
  String sprintSlowRow(String time) {
    return '$time, one of the slowest';
  }
}
