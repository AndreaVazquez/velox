import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'Velox'**
  String get appTitle;

  /// No description provided for @navToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get navToday;

  /// No description provided for @navLessons.
  ///
  /// In es, this message translates to:
  /// **'Lecciones'**
  String get navLessons;

  /// No description provided for @navPractice.
  ///
  /// In es, this message translates to:
  /// **'Práctica'**
  String get navPractice;

  /// No description provided for @navProgress.
  ///
  /// In es, this message translates to:
  /// **'Progreso'**
  String get navProgress;

  /// No description provided for @greetingMorning.
  ///
  /// In es, this message translates to:
  /// **'Buenos días'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In es, this message translates to:
  /// **'Buenas tardes'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In es, this message translates to:
  /// **'Buenas noches'**
  String get greetingEvening;

  /// No description provided for @homeForToday.
  ///
  /// In es, this message translates to:
  /// **'Para hoy'**
  String get homeForToday;

  /// No description provided for @homeReviewDue.
  ///
  /// In es, this message translates to:
  /// **'Repaso pendiente'**
  String get homeReviewDue;

  /// No description provided for @homeReviewDueOne.
  ///
  /// In es, this message translates to:
  /// **'{title} toca hoy'**
  String homeReviewDueOne(String title);

  /// No description provided for @dueTodayCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 técnica toca hoy} other{{count} técnicas tocan hoy}}'**
  String dueTodayCount(int count);

  /// No description provided for @sprintRowTitle.
  ///
  /// In es, this message translates to:
  /// **'{minutes, plural, =1{Contrarreloj de 1 minuto} other{Contrarreloj de {minutes} minutos}}'**
  String sprintRowTitle(int minutes);

  /// No description provided for @bestScore.
  ///
  /// In es, this message translates to:
  /// **'Récord {score}'**
  String bestScore(int score);

  /// No description provided for @noBestScore.
  ///
  /// In es, this message translates to:
  /// **'Sin récord'**
  String get noBestScore;

  /// No description provided for @todayCorrect.
  ///
  /// In es, this message translates to:
  /// **'aciertos hoy'**
  String get todayCorrect;

  /// No description provided for @goalReached.
  ///
  /// In es, this message translates to:
  /// **'Objetivo cumplido'**
  String get goalReached;

  /// No description provided for @streakDays.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{día seguido} other{días seguidos}}'**
  String streakDays(int count);

  /// No description provided for @nextLesson.
  ///
  /// In es, this message translates to:
  /// **'Siguiente lección'**
  String get nextLesson;

  /// No description provided for @moduleLabel.
  ///
  /// In es, this message translates to:
  /// **'Módulo {number} · {title}'**
  String moduleLabel(int number, String title);

  /// No description provided for @continueLesson.
  ///
  /// In es, this message translates to:
  /// **'Seguir con la lección'**
  String get continueLesson;

  /// No description provided for @startLesson.
  ///
  /// In es, this message translates to:
  /// **'Empezar la lección'**
  String get startLesson;

  /// No description provided for @trickOfTheDay.
  ///
  /// In es, this message translates to:
  /// **'Truco del día'**
  String get trickOfTheDay;

  /// No description provided for @trickOfTheDayLabel.
  ///
  /// In es, this message translates to:
  /// **'Truco del día: {title}'**
  String trickOfTheDayLabel(String title);

  /// No description provided for @lessonsSummary.
  ///
  /// In es, this message translates to:
  /// **'{techniques} técnicas · {modules} módulos'**
  String lessonsSummary(int techniques, int modules);

  /// No description provided for @close.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get close;

  /// No description provided for @back.
  ///
  /// In es, this message translates to:
  /// **'Atrás'**
  String get back;

  /// No description provided for @practiceAction.
  ///
  /// In es, this message translates to:
  /// **'Practicar'**
  String get practiceAction;

  /// No description provided for @pageOf.
  ///
  /// In es, this message translates to:
  /// **'Página {current} de {total}'**
  String pageOf(int current, int total);

  /// No description provided for @lessonShowFirstStep.
  ///
  /// In es, this message translates to:
  /// **'Ver el primer paso'**
  String get lessonShowFirstStep;

  /// No description provided for @lessonNextStep.
  ///
  /// In es, this message translates to:
  /// **'Siguiente paso'**
  String get lessonNextStep;

  /// No description provided for @lessonNextExample.
  ///
  /// In es, this message translates to:
  /// **'Siguiente ejemplo'**
  String get lessonNextExample;

  /// No description provided for @continueAction.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get continueAction;

  /// No description provided for @startLevel.
  ///
  /// In es, this message translates to:
  /// **'Empezar nivel {level}'**
  String startLevel(int level);

  /// No description provided for @sources.
  ///
  /// In es, this message translates to:
  /// **'Fuentes'**
  String get sources;

  /// No description provided for @theRule.
  ///
  /// In es, this message translates to:
  /// **'La regla'**
  String get theRule;

  /// No description provided for @rulePageNext.
  ///
  /// In es, this message translates to:
  /// **'Ahora, dos ejemplos paso a paso.'**
  String get rulePageNext;

  /// No description provided for @exampleOf.
  ///
  /// In es, this message translates to:
  /// **'Ejemplo {index} de {total}'**
  String exampleOf(int index, int total);

  /// No description provided for @allSteps.
  ///
  /// In es, this message translates to:
  /// **'Todos los pasos'**
  String get allSteps;

  /// No description provided for @boardTry.
  ///
  /// In es, this message translates to:
  /// **'Inténtalo de cabeza.'**
  String get boardTry;

  /// No description provided for @boardThen.
  ///
  /// In es, this message translates to:
  /// **'Después, mira los pasos uno a uno.'**
  String get boardThen;

  /// No description provided for @stepOf.
  ///
  /// In es, this message translates to:
  /// **'Paso {number} de {total}'**
  String stepOf(int number, int total);

  /// No description provided for @noStepsShown.
  ///
  /// In es, this message translates to:
  /// **'Sin pasos mostrados'**
  String get noStepsShown;

  /// No description provided for @whyItWorks.
  ///
  /// In es, this message translates to:
  /// **'Por qué funciona'**
  String get whyItWorks;

  /// No description provided for @tip.
  ///
  /// In es, this message translates to:
  /// **'Consejo'**
  String get tip;

  /// No description provided for @chooseLevel.
  ///
  /// In es, this message translates to:
  /// **'Elige nivel'**
  String get chooseLevel;

  /// No description provided for @chooseLevelInfo.
  ///
  /// In es, this message translates to:
  /// **'Diez ejercicios por nivel. Con ocho aciertos sin pistas, ganas una estrella.'**
  String get chooseLevelInfo;

  /// No description provided for @levelN.
  ///
  /// In es, this message translates to:
  /// **'Nivel {level}'**
  String levelN(int level);

  /// No description provided for @levelLabel.
  ///
  /// In es, this message translates to:
  /// **'Nivel {level}, {name}'**
  String levelLabel(int level, String name);

  /// No description provided for @levelUpNext.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get levelUpNext;

  /// No description provided for @levelPace.
  ///
  /// In es, this message translates to:
  /// **'Ritmo fluido: {seconds} por ejercicio'**
  String levelPace(String seconds);

  /// No description provided for @levelBest.
  ///
  /// In es, this message translates to:
  /// **'Mejor: {accuracy} · {time} de media'**
  String levelBest(String accuracy, String time);

  /// No description provided for @noTechniquesYet.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay técnicas que practicar.'**
  String get noTechniquesYet;

  /// No description provided for @leaveSessionTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Salir de la práctica?'**
  String get leaveSessionTitle;

  /// No description provided for @leaveSessionBody.
  ///
  /// In es, this message translates to:
  /// **'Las respuestas de esta sesión no se guardarán.'**
  String get leaveSessionBody;

  /// No description provided for @keepGoing.
  ///
  /// In es, this message translates to:
  /// **'Seguir'**
  String get keepGoing;

  /// No description provided for @leave.
  ///
  /// In es, this message translates to:
  /// **'Salir'**
  String get leave;

  /// No description provided for @progressLesson.
  ///
  /// In es, this message translates to:
  /// **'Nivel {level} · {current} de {total}'**
  String progressLesson(int level, int current, int total);

  /// No description provided for @progressReview.
  ///
  /// In es, this message translates to:
  /// **'Repaso · {current} de {total}'**
  String progressReview(int current, int total);

  /// No description provided for @progressCustom.
  ///
  /// In es, this message translates to:
  /// **'Entrenamiento · {current} de {total}'**
  String progressCustom(int current, int total);

  /// No description provided for @hint.
  ///
  /// In es, this message translates to:
  /// **'Pista'**
  String get hint;

  /// No description provided for @hintCount.
  ///
  /// In es, this message translates to:
  /// **'Pista {shown}/{total}'**
  String hintCount(int shown, int total);

  /// No description provided for @check.
  ///
  /// In es, this message translates to:
  /// **'Comprobar'**
  String get check;

  /// No description provided for @solution.
  ///
  /// In es, this message translates to:
  /// **'Solución'**
  String get solution;

  /// No description provided for @exercises.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 ejercicio} other{{count} ejercicios}}'**
  String exercises(int count);

  /// No description provided for @reviewComplete.
  ///
  /// In es, this message translates to:
  /// **'Repaso completado'**
  String get reviewComplete;

  /// No description provided for @practiceComplete.
  ///
  /// In es, this message translates to:
  /// **'Entrenamiento completado'**
  String get practiceComplete;

  /// No description provided for @levelPassed.
  ///
  /// In es, this message translates to:
  /// **'Nivel superado'**
  String get levelPassed;

  /// No description provided for @wellDone.
  ///
  /// In es, this message translates to:
  /// **'Muy bien'**
  String get wellDone;

  /// No description provided for @almostThere.
  ///
  /// In es, this message translates to:
  /// **'Casi lo tienes'**
  String get almostThere;

  /// No description provided for @timeToReview.
  ///
  /// In es, this message translates to:
  /// **'Toca repasar'**
  String get timeToReview;

  /// No description provided for @resultsLessonSubtitle.
  ///
  /// In es, this message translates to:
  /// **'{title} · Nivel {level}'**
  String resultsLessonSubtitle(String title, int level);

  /// No description provided for @resultsMixSubtitle.
  ///
  /// In es, this message translates to:
  /// **'{exercises} de {techniques, plural, =1{1 técnica} other{{techniques} técnicas}}'**
  String resultsMixSubtitle(String exercises, int techniques);

  /// No description provided for @reviewMessageGood.
  ///
  /// In es, this message translates to:
  /// **'Lo que has hecho bien volverá dentro de unos días; lo que ha costado, antes.'**
  String get reviewMessageGood;

  /// No description provided for @reviewMessageWeak.
  ///
  /// In es, this message translates to:
  /// **'Las técnicas con más fallos volverán pronto en los repasos.'**
  String get reviewMessageWeak;

  /// No description provided for @notPassedMessage.
  ///
  /// In es, this message translates to:
  /// **'Hacen falta ocho aciertos sin pistas. Repasa la lección o inténtalo otra vez.'**
  String get notPassedMessage;

  /// No description provided for @paceGood.
  ///
  /// In es, this message translates to:
  /// **'Y con buen ritmo: menos de {seconds} por ejercicio.'**
  String paceGood(String seconds);

  /// No description provided for @paceNext.
  ///
  /// In es, this message translates to:
  /// **'Siguiente objetivo: bajar de {seconds} por ejercicio.'**
  String paceNext(String seconds);

  /// No description provided for @starEarned.
  ///
  /// In es, this message translates to:
  /// **'Ganas una estrella. {pace}'**
  String starEarned(String pace);

  /// No description provided for @toReview.
  ///
  /// In es, this message translates to:
  /// **'Para revisar'**
  String get toReview;

  /// No description provided for @done.
  ///
  /// In es, this message translates to:
  /// **'Terminar'**
  String get done;

  /// No description provided for @anotherRound.
  ///
  /// In es, this message translates to:
  /// **'Otra ronda'**
  String get anotherRound;

  /// No description provided for @nextLevel.
  ///
  /// In es, this message translates to:
  /// **'Siguiente nivel'**
  String get nextLevel;

  /// No description provided for @repeatLevel.
  ///
  /// In es, this message translates to:
  /// **'Repetir nivel {level}'**
  String repeatLevel(int level);

  /// No description provided for @tryAgain.
  ///
  /// In es, this message translates to:
  /// **'Intentarlo de nuevo'**
  String get tryAgain;

  /// No description provided for @reviewLesson.
  ///
  /// In es, this message translates to:
  /// **'Repasar la lección'**
  String get reviewLesson;

  /// No description provided for @starsOf.
  ///
  /// In es, this message translates to:
  /// **'{count} de {total} estrellas'**
  String starsOf(int count, int total);

  /// No description provided for @statNoHints.
  ///
  /// In es, this message translates to:
  /// **'sin pistas'**
  String get statNoHints;

  /// No description provided for @statAverageTime.
  ///
  /// In es, this message translates to:
  /// **'tiempo medio'**
  String get statAverageTime;

  /// No description provided for @statBestStreak.
  ///
  /// In es, this message translates to:
  /// **'mejor racha'**
  String get statBestStreak;

  /// No description provided for @hintedExtra.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Un acierto más con pista} other{{count} aciertos más con pista}}'**
  String hintedExtra(int count);

  /// No description provided for @seeSolutionOf.
  ///
  /// In es, this message translates to:
  /// **'Ver la solución de {question}'**
  String seeSolutionOf(String question);

  /// No description provided for @noAnswer.
  ///
  /// In es, this message translates to:
  /// **'Sin respuesta'**
  String get noAnswer;

  /// No description provided for @youAnswered.
  ///
  /// In es, this message translates to:
  /// **'Respondiste {answer}'**
  String youAnswered(String answer);

  /// No description provided for @leaveSprintTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Abandonar la ronda?'**
  String get leaveSprintTitle;

  /// No description provided for @leaveSprintBody.
  ///
  /// In es, this message translates to:
  /// **'Esta ronda no contará para tu récord.'**
  String get leaveSprintBody;

  /// No description provided for @skip.
  ///
  /// In es, this message translates to:
  /// **'Pasar'**
  String get skip;

  /// No description provided for @sprintEyebrow.
  ///
  /// In es, this message translates to:
  /// **'Contrarreloj · {minutes, plural, =1{1 minuto} other{{minutes} minutos}}'**
  String sprintEyebrow(int minutes);

  /// No description provided for @getReady.
  ///
  /// In es, this message translates to:
  /// **'Prepárate'**
  String get getReady;

  /// No description provided for @autoCheck.
  ///
  /// In es, this message translates to:
  /// **'La respuesta se valida sola al escribirla.'**
  String get autoCheck;

  /// No description provided for @sprintHeader.
  ///
  /// In es, this message translates to:
  /// **'Contrarreloj · {summary}'**
  String sprintHeader(String summary);

  /// No description provided for @correctWord.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{acierto} other{aciertos}}'**
  String correctWord(int count);

  /// No description provided for @firstBest.
  ///
  /// In es, this message translates to:
  /// **'Primer récord'**
  String get firstBest;

  /// No description provided for @newBest.
  ///
  /// In es, this message translates to:
  /// **'Nuevo récord (antes {previous})'**
  String newBest(int previous);

  /// No description provided for @bestColon.
  ///
  /// In es, this message translates to:
  /// **'Récord: {score}'**
  String bestColon(int score);

  /// No description provided for @perMinute.
  ///
  /// In es, this message translates to:
  /// **'por minuto'**
  String get perMinute;

  /// No description provided for @skippedWord.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{pasada} other{pasadas}}'**
  String skippedWord(int count);

  /// No description provided for @again.
  ///
  /// In es, this message translates to:
  /// **'Otra vez'**
  String get again;

  /// No description provided for @none.
  ///
  /// In es, this message translates to:
  /// **'Ninguna'**
  String get none;

  /// No description provided for @all.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get all;

  /// No description provided for @freePractice.
  ///
  /// In es, this message translates to:
  /// **'Práctica libre'**
  String get freePractice;

  /// No description provided for @freePracticeInfo.
  ///
  /// In es, this message translates to:
  /// **'Los ejercicios de las técnicas que elijas se mezclan.'**
  String get freePracticeInfo;

  /// No description provided for @myLevel.
  ///
  /// In es, this message translates to:
  /// **'Mi nivel'**
  String get myLevel;

  /// No description provided for @chooseAtLeastOne.
  ///
  /// In es, this message translates to:
  /// **'Elige al menos una técnica'**
  String get chooseAtLeastOne;

  /// No description provided for @startWithTechniques.
  ///
  /// In es, this message translates to:
  /// **'Empezar · {count, plural, =1{1 técnica} other{{count} técnicas}}'**
  String startWithTechniques(int count);

  /// No description provided for @review.
  ///
  /// In es, this message translates to:
  /// **'Repaso'**
  String get review;

  /// No description provided for @reviewUpToDate.
  ///
  /// In es, this message translates to:
  /// **'Al día. Puedes adelantar uno'**
  String get reviewUpToDate;

  /// No description provided for @reviewLocked.
  ///
  /// In es, this message translates to:
  /// **'Aparecerá al completar tu primera lección'**
  String get reviewLocked;

  /// No description provided for @freePracticeSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Elige técnicas y nivel'**
  String get freePracticeSubtitle;

  /// No description provided for @sprintTitle.
  ///
  /// In es, this message translates to:
  /// **'Contrarreloj'**
  String get sprintTitle;

  /// No description provided for @sprintInfo.
  ///
  /// In es, this message translates to:
  /// **'Cuentas o técnicas contra el reloj, sin pistas.'**
  String get sprintInfo;

  /// No description provided for @operations.
  ///
  /// In es, this message translates to:
  /// **'Operaciones'**
  String get operations;

  /// No description provided for @level.
  ///
  /// In es, this message translates to:
  /// **'Nivel'**
  String get level;

  /// No description provided for @time.
  ///
  /// In es, this message translates to:
  /// **'Tiempo'**
  String get time;

  /// No description provided for @minutes.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 minuto} other{{count} minutos}}'**
  String minutes(int count);

  /// No description provided for @start.
  ///
  /// In es, this message translates to:
  /// **'Empezar'**
  String get start;

  /// No description provided for @settings.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get settings;

  /// No description provided for @activity.
  ///
  /// In es, this message translates to:
  /// **'Actividad'**
  String get activity;

  /// No description provided for @lastWeeks.
  ///
  /// In es, this message translates to:
  /// **'Últimas {weeks} semanas'**
  String lastWeeks(int weeks);

  /// No description provided for @techniques.
  ///
  /// In es, this message translates to:
  /// **'Técnicas'**
  String get techniques;

  /// No description provided for @starsAndNextReview.
  ///
  /// In es, this message translates to:
  /// **'Estrellas y próximo repaso'**
  String get starsAndNextReview;

  /// No description provided for @streak.
  ///
  /// In es, this message translates to:
  /// **'Racha'**
  String get streak;

  /// No description provided for @bestStreakDays.
  ///
  /// In es, this message translates to:
  /// **'Mejor: {count, plural, =1{1 día} other{{count} días}}'**
  String bestStreakDays(int count);

  /// No description provided for @correctTotal.
  ///
  /// In es, this message translates to:
  /// **'Aciertos'**
  String get correctTotal;

  /// No description provided for @outOfExercises.
  ///
  /// In es, this message translates to:
  /// **'de {count} ejercicios'**
  String outOfExercises(String count);

  /// No description provided for @accuracy.
  ///
  /// In es, this message translates to:
  /// **'Precisión'**
  String get accuracy;

  /// No description provided for @withOrWithoutHints.
  ///
  /// In es, this message translates to:
  /// **'con o sin pistas'**
  String get withOrWithoutHints;

  /// No description provided for @averageTime.
  ///
  /// In es, this message translates to:
  /// **'Tiempo medio'**
  String get averageTime;

  /// No description provided for @perCorrectAnswer.
  ///
  /// In es, this message translates to:
  /// **'por acierto'**
  String get perCorrectAnswer;

  /// No description provided for @sprintChartSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Aciertos por ronda · {summary}'**
  String sprintChartSubtitle(String summary);

  /// No description provided for @sprintChartEmpty.
  ///
  /// In es, this message translates to:
  /// **'Juega tu primera ronda para empezar a medir tu velocidad.'**
  String get sprintChartEmpty;

  /// No description provided for @sprintChartOneMore.
  ///
  /// In es, this message translates to:
  /// **'Una ronda más con la misma configuración y verás aquí tu evolución.'**
  String get sprintChartOneMore;

  /// No description provided for @notPracticed.
  ///
  /// In es, this message translates to:
  /// **'Sin practicar'**
  String get notPracticed;

  /// No description provided for @reviewToday.
  ///
  /// In es, this message translates to:
  /// **'repaso hoy'**
  String get reviewToday;

  /// No description provided for @reviewTomorrow.
  ///
  /// In es, this message translates to:
  /// **'repaso mañana'**
  String get reviewTomorrow;

  /// No description provided for @reviewInDays.
  ///
  /// In es, this message translates to:
  /// **'repaso en {days} días'**
  String reviewInDays(int days);

  /// No description provided for @eraseTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar todo el progreso?'**
  String get eraseTitle;

  /// No description provided for @eraseBody.
  ///
  /// In es, this message translates to:
  /// **'Se eliminarán las estrellas, los repasos programados, las rachas y los récords. Esta acción no se puede deshacer.'**
  String get eraseBody;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @erase.
  ///
  /// In es, this message translates to:
  /// **'Borrar'**
  String get erase;

  /// No description provided for @progressErased.
  ///
  /// In es, this message translates to:
  /// **'Progreso borrado'**
  String get progressErased;

  /// No description provided for @appearance.
  ///
  /// In es, this message translates to:
  /// **'Apariencia'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get themeDark;

  /// No description provided for @language.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get language;

  /// No description provided for @dailyGoal.
  ///
  /// In es, this message translates to:
  /// **'Objetivo diario'**
  String get dailyGoal;

  /// No description provided for @dailyGoalInfo.
  ///
  /// In es, this message translates to:
  /// **'Aciertos que quieres sumar cada día.'**
  String get dailyGoalInfo;

  /// No description provided for @reminder.
  ///
  /// In es, this message translates to:
  /// **'Avisos'**
  String get reminder;

  /// No description provided for @dailyReminder.
  ///
  /// In es, this message translates to:
  /// **'Recordatorio diario'**
  String get dailyReminder;

  /// No description provided for @reminderOn.
  ///
  /// In es, this message translates to:
  /// **'A las {time}, si ese día aún no has practicado'**
  String reminderOn(String time);

  /// No description provided for @reminderOff.
  ///
  /// In es, this message translates to:
  /// **'Un aviso al día para mantener la racha'**
  String get reminderOff;

  /// No description provided for @reminderTime.
  ///
  /// In es, this message translates to:
  /// **'Hora'**
  String get reminderTime;

  /// No description provided for @notificationsBlocked.
  ///
  /// In es, this message translates to:
  /// **'Las notificaciones de Velox están desactivadas. Puedes activarlas en los ajustes del sistema.'**
  String get notificationsBlocked;

  /// No description provided for @vibration.
  ///
  /// In es, this message translates to:
  /// **'Vibración'**
  String get vibration;

  /// No description provided for @vibrationInfo.
  ///
  /// In es, this message translates to:
  /// **'Al pulsar teclas y al acertar o fallar'**
  String get vibrationInfo;

  /// No description provided for @about.
  ///
  /// In es, this message translates to:
  /// **'Acerca de'**
  String get about;

  /// No description provided for @sourcesAndCredits.
  ///
  /// In es, this message translates to:
  /// **'Fuentes y créditos'**
  String get sourcesAndCredits;

  /// No description provided for @licenses.
  ///
  /// In es, this message translates to:
  /// **'Licencias'**
  String get licenses;

  /// No description provided for @licensesInfo.
  ///
  /// In es, this message translates to:
  /// **'Código abierto y tipografía Inter (SIL Open Font License)'**
  String get licensesInfo;

  /// No description provided for @eraseProgress.
  ///
  /// In es, this message translates to:
  /// **'Borrar el progreso'**
  String get eraseProgress;

  /// No description provided for @sourcesIntro.
  ///
  /// In es, this message translates to:
  /// **'Cada lección indica sus fuentes en la primera página; aquí están todas. Los métodos se han reescrito y comprobado uno a uno, y los ejercicios se generan en la propia app.'**
  String get sourcesIntro;

  /// No description provided for @videos.
  ///
  /// In es, this message translates to:
  /// **'Vídeos'**
  String get videos;

  /// No description provided for @booksAndResearch.
  ///
  /// In es, this message translates to:
  /// **'Libros e investigación'**
  String get booksAndResearch;

  /// No description provided for @websitesAndMaterials.
  ///
  /// In es, this message translates to:
  /// **'Webs y materiales didácticos'**
  String get websitesAndMaterials;

  /// No description provided for @heatmapLabel.
  ///
  /// In es, this message translates to:
  /// **'Actividad de las últimas {weeks} semanas: {days} días con aciertos'**
  String heatmapLabel(int weeks, int days);

  /// No description provided for @less.
  ///
  /// In es, this message translates to:
  /// **'Menos'**
  String get less;

  /// No description provided for @more.
  ///
  /// In es, this message translates to:
  /// **'Más'**
  String get more;

  /// No description provided for @tapADay.
  ///
  /// In es, this message translates to:
  /// **'Toca un día'**
  String get tapADay;

  /// No description provided for @noPractice.
  ///
  /// In es, this message translates to:
  /// **'Sin práctica'**
  String get noPractice;

  /// No description provided for @correctAnswers.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 acierto} other{{count} aciertos}}'**
  String correctAnswers(int count);

  /// No description provided for @trendLabel.
  ///
  /// In es, this message translates to:
  /// **'Evolución de {rounds} rondas. Última: {last} aciertos. Récord: {best}.'**
  String trendLabel(int rounds, int last, int best);

  /// No description provided for @inLastRound.
  ///
  /// In es, this message translates to:
  /// **'en la última ronda'**
  String get inLastRound;

  /// No description provided for @correctOn.
  ///
  /// In es, this message translates to:
  /// **'aciertos · {date}'**
  String correctOn(String date);

  /// No description provided for @emptyAnswer.
  ///
  /// In es, this message translates to:
  /// **'Respuesta vacía'**
  String get emptyAnswer;

  /// No description provided for @yourAnswer.
  ///
  /// In es, this message translates to:
  /// **'Tu respuesta: {text}'**
  String yourAnswer(String text);

  /// No description provided for @correctAnswer.
  ///
  /// In es, this message translates to:
  /// **'Respuesta correcta'**
  String get correctAnswer;

  /// No description provided for @correct.
  ///
  /// In es, this message translates to:
  /// **'Correcto'**
  String get correct;

  /// No description provided for @deleteKey.
  ///
  /// In es, this message translates to:
  /// **'Borrar'**
  String get deleteKey;

  /// No description provided for @decimalKey.
  ///
  /// In es, this message translates to:
  /// **'Coma decimal'**
  String get decimalKey;

  /// No description provided for @reminderChannel.
  ///
  /// In es, this message translates to:
  /// **'Recordatorios'**
  String get reminderChannel;

  /// No description provided for @reminderChannelInfo.
  ///
  /// In es, this message translates to:
  /// **'Un aviso diario para practicar'**
  String get reminderChannelInfo;

  /// No description provided for @reminderTitle1.
  ///
  /// In es, this message translates to:
  /// **'Hora de practicar'**
  String get reminderTitle1;

  /// No description provided for @reminderBody1.
  ///
  /// In es, this message translates to:
  /// **'Diez ejercicios de cálculo mental te llevan unos dos minutos.'**
  String get reminderBody1;

  /// No description provided for @reminderTitle2.
  ///
  /// In es, this message translates to:
  /// **'¿Una ronda contrarreloj?'**
  String get reminderTitle2;

  /// No description provided for @reminderBody2.
  ///
  /// In es, this message translates to:
  /// **'Un minuto de cuentas para mantener la agilidad.'**
  String get reminderBody2;

  /// No description provided for @reminderTitle3.
  ///
  /// In es, this message translates to:
  /// **'Tus repasos te esperan'**
  String get reminderTitle3;

  /// No description provided for @reminderBody3.
  ///
  /// In es, this message translates to:
  /// **'Repasar a intervalos ayuda a no olvidar las técnicas.'**
  String get reminderBody3;

  /// No description provided for @placementTitle.
  ///
  /// In es, this message translates to:
  /// **'Prueba de nivel'**
  String get placementTitle;

  /// No description provided for @placementRowSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Unos minutos para saltarte lo que ya sabes'**
  String get placementRowSubtitle;

  /// No description provided for @placementLink.
  ///
  /// In es, this message translates to:
  /// **'Hacer la prueba de nivel'**
  String get placementLink;

  /// No description provided for @placementIntro.
  ///
  /// In es, this message translates to:
  /// **'Una pregunta por técnica, sin pistas. Si la resuelves bien y con soltura, la técnica se da por sabida: no tendrás que hacer su lección y pasará a tus repasos.'**
  String get placementIntro;

  /// No description provided for @placementIntroSkip.
  ///
  /// In es, this message translates to:
  /// **'Si no conoces una técnica, pulsa «No lo sé» y sigue. Tras dos fallos seguidos en un módulo, la prueba pasa al siguiente.'**
  String get placementIntroSkip;

  /// No description provided for @placementMaxQuestions.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Como mucho, 1 pregunta.} other{Como mucho, {count} preguntas.}}'**
  String placementMaxQuestions(int count);

  /// No description provided for @placementNoneLeft.
  ///
  /// In es, this message translates to:
  /// **'Ya has superado o convalidado todas las técnicas, así que no queda nada que comprobar.'**
  String get placementNoneLeft;

  /// No description provided for @dontKnow.
  ///
  /// In es, this message translates to:
  /// **'No lo sé'**
  String get dontKnow;

  /// No description provided for @leavePlacementTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Salir de la prueba?'**
  String get leavePlacementTitle;

  /// No description provided for @leavePlacementBody.
  ///
  /// In es, this message translates to:
  /// **'No se guardará ningún resultado.'**
  String get leavePlacementBody;

  /// No description provided for @placementResultTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu punto de partida'**
  String get placementResultTitle;

  /// No description provided for @placementKnownLabel.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{técnica que ya dominas} other{técnicas que ya dominas}}'**
  String placementKnownLabel(int count);

  /// No description provided for @placementStartAt.
  ///
  /// In es, this message translates to:
  /// **'Empezarás por «{title}». Las técnicas que dominas pasan a los repasos y sus lecciones siguen disponibles.'**
  String placementStartAt(String title);

  /// No description provided for @placementStartFromScratch.
  ///
  /// In es, this message translates to:
  /// **'Empezarás por el principio, con «{title}».'**
  String placementStartFromScratch(String title);

  /// No description provided for @placementAllKnown.
  ///
  /// In es, this message translates to:
  /// **'Dominas todas las técnicas por las que se ha preguntado. Los repasos se encargarán de mantenerlas.'**
  String get placementAllKnown;

  /// No description provided for @statusKnown.
  ///
  /// In es, this message translates to:
  /// **'La dominas'**
  String get statusKnown;

  /// No description provided for @statusSlow.
  ///
  /// In es, this message translates to:
  /// **'Bien, pero despacio'**
  String get statusSlow;

  /// No description provided for @statusMissed.
  ///
  /// In es, this message translates to:
  /// **'Por aprender'**
  String get statusMissed;

  /// No description provided for @statusNotAsked.
  ///
  /// In es, this message translates to:
  /// **'Sin preguntar'**
  String get statusNotAsked;

  /// No description provided for @placedBadge.
  ///
  /// In es, this message translates to:
  /// **'Convalidada en la prueba de nivel'**
  String get placedBadge;

  /// No description provided for @sprintType.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get sprintType;

  /// No description provided for @kindBasic.
  ///
  /// In es, this message translates to:
  /// **'Cuentas'**
  String get kindBasic;

  /// No description provided for @whichTechniques.
  ///
  /// In es, this message translates to:
  /// **'Qué técnicas'**
  String get whichTechniques;

  /// No description provided for @sourcePracticed.
  ///
  /// In es, this message translates to:
  /// **'Las que he practicado'**
  String get sourcePracticed;

  /// No description provided for @sourceNote.
  ///
  /// In es, this message translates to:
  /// **'Cada técnica sale en el nivel que ya dominas.'**
  String get sourceNote;

  /// No description provided for @sourcePracticedEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no has practicado ninguna técnica, así que saldrán las del módulo 1.'**
  String get sourcePracticedEmpty;

  /// No description provided for @sprintSkippedRow.
  ///
  /// In es, this message translates to:
  /// **'La pasaste'**
  String get sprintSkippedRow;

  /// No description provided for @sprintSlowRow.
  ///
  /// In es, this message translates to:
  /// **'{time}, de las más lentas'**
  String sprintSlowRow(String time);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
