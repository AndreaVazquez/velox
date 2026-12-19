// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Velox';

  @override
  String get navToday => 'Hoy';

  @override
  String get navLessons => 'Lecciones';

  @override
  String get navPractice => 'Práctica';

  @override
  String get navProgress => 'Progreso';

  @override
  String get greetingMorning => 'Buenos días';

  @override
  String get greetingAfternoon => 'Buenas tardes';

  @override
  String get greetingEvening => 'Buenas noches';

  @override
  String get homeForToday => 'Para hoy';

  @override
  String get homeReviewDue => 'Repaso pendiente';

  @override
  String homeReviewDueOne(String title) {
    return '$title toca hoy';
  }

  @override
  String dueTodayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count técnicas tocan hoy',
      one: '1 técnica toca hoy',
    );
    return '$_temp0';
  }

  @override
  String sprintRowTitle(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Contrarreloj de $minutes minutos',
      one: 'Contrarreloj de 1 minuto',
    );
    return '$_temp0';
  }

  @override
  String bestScore(int score) {
    return 'Récord $score';
  }

  @override
  String get noBestScore => 'Sin récord';

  @override
  String get todayCorrect => 'aciertos hoy';

  @override
  String get goalReached => 'Objetivo cumplido';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'días seguidos',
      one: 'día seguido',
    );
    return '$_temp0';
  }

  @override
  String get nextLesson => 'Siguiente lección';

  @override
  String moduleLabel(int number, String title) {
    return 'Módulo $number · $title';
  }

  @override
  String get continueLesson => 'Seguir con la lección';

  @override
  String get startLesson => 'Empezar la lección';

  @override
  String get trickOfTheDay => 'Truco del día';

  @override
  String trickOfTheDayLabel(String title) {
    return 'Truco del día: $title';
  }

  @override
  String lessonsSummary(int techniques, int modules) {
    return '$techniques técnicas · $modules módulos';
  }

  @override
  String get close => 'Cerrar';

  @override
  String get back => 'Atrás';

  @override
  String get practiceAction => 'Practicar';

  @override
  String pageOf(int current, int total) {
    return 'Página $current de $total';
  }

  @override
  String get lessonShowFirstStep => 'Ver el primer paso';

  @override
  String get lessonNextStep => 'Siguiente paso';

  @override
  String get lessonNextExample => 'Siguiente ejemplo';

  @override
  String get continueAction => 'Continuar';

  @override
  String startLevel(int level) {
    return 'Empezar nivel $level';
  }

  @override
  String get sources => 'Fuentes';

  @override
  String get theRule => 'La regla';

  @override
  String get rulePageNext => 'Ahora, dos ejemplos paso a paso.';

  @override
  String exampleOf(int index, int total) {
    return 'Ejemplo $index de $total';
  }

  @override
  String get allSteps => 'Todos los pasos';

  @override
  String get boardTry => 'Inténtalo de cabeza.';

  @override
  String get boardThen => 'Después, mira los pasos uno a uno.';

  @override
  String stepOf(int number, int total) {
    return 'Paso $number de $total';
  }

  @override
  String get noStepsShown => 'Sin pasos mostrados';

  @override
  String get whyItWorks => 'Por qué funciona';

  @override
  String get tip => 'Consejo';

  @override
  String get chooseLevel => 'Elige nivel';

  @override
  String get chooseLevelInfo =>
      'Diez ejercicios por nivel. Con ocho aciertos sin pistas, ganas una estrella.';

  @override
  String levelN(int level) {
    return 'Nivel $level';
  }

  @override
  String levelLabel(int level, String name) {
    return 'Nivel $level, $name';
  }

  @override
  String get levelUpNext => 'Siguiente';

  @override
  String levelPace(String seconds) {
    return 'Ritmo fluido: $seconds por ejercicio';
  }

  @override
  String levelBest(String accuracy, String time) {
    return 'Mejor: $accuracy · $time de media';
  }

  @override
  String get noTechniquesYet => 'Todavía no hay técnicas que practicar.';

  @override
  String get leaveSessionTitle => '¿Salir de la práctica?';

  @override
  String get leaveSessionBody =>
      'Las respuestas de esta sesión no se guardarán.';

  @override
  String get keepGoing => 'Seguir';

  @override
  String get leave => 'Salir';

  @override
  String progressLesson(int level, int current, int total) {
    return 'Nivel $level · $current de $total';
  }

  @override
  String progressReview(int current, int total) {
    return 'Repaso · $current de $total';
  }

  @override
  String progressCustom(int current, int total) {
    return 'Entrenamiento · $current de $total';
  }

  @override
  String get hint => 'Pista';

  @override
  String hintCount(int shown, int total) {
    return 'Pista $shown/$total';
  }

  @override
  String get check => 'Comprobar';

  @override
  String get solution => 'Solución';

  @override
  String exercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ejercicios',
      one: '1 ejercicio',
    );
    return '$_temp0';
  }

  @override
  String get reviewComplete => 'Repaso completado';

  @override
  String get practiceComplete => 'Entrenamiento completado';

  @override
  String get levelPassed => 'Nivel superado';

  @override
  String get wellDone => 'Muy bien';

  @override
  String get almostThere => 'Casi lo tienes';

  @override
  String get timeToReview => 'Toca repasar';

  @override
  String resultsLessonSubtitle(String title, int level) {
    return '$title · Nivel $level';
  }

  @override
  String resultsMixSubtitle(String exercises, int techniques) {
    String _temp0 = intl.Intl.pluralLogic(
      techniques,
      locale: localeName,
      other: '$techniques técnicas',
      one: '1 técnica',
    );
    return '$exercises de $_temp0';
  }

  @override
  String get reviewMessageGood =>
      'Lo que has hecho bien volverá dentro de unos días; lo que ha costado, antes.';

  @override
  String get reviewMessageWeak =>
      'Las técnicas con más fallos volverán pronto en los repasos.';

  @override
  String get notPassedMessage =>
      'Hacen falta ocho aciertos sin pistas. Repasa la lección o inténtalo otra vez.';

  @override
  String paceGood(String seconds) {
    return 'Y con buen ritmo: menos de $seconds por ejercicio.';
  }

  @override
  String paceNext(String seconds) {
    return 'Siguiente objetivo: bajar de $seconds por ejercicio.';
  }

  @override
  String starEarned(String pace) {
    return 'Ganas una estrella. $pace';
  }

  @override
  String get toReview => 'Para revisar';

  @override
  String get done => 'Terminar';

  @override
  String get anotherRound => 'Otra ronda';

  @override
  String get nextLevel => 'Siguiente nivel';

  @override
  String repeatLevel(int level) {
    return 'Repetir nivel $level';
  }

  @override
  String get tryAgain => 'Intentarlo de nuevo';

  @override
  String get reviewLesson => 'Repasar la lección';

  @override
  String starsOf(int count, int total) {
    return '$count de $total estrellas';
  }

  @override
  String get statNoHints => 'sin pistas';

  @override
  String get statAverageTime => 'tiempo medio';

  @override
  String get statBestStreak => 'mejor racha';

  @override
  String hintedExtra(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aciertos más con pista',
      one: 'Un acierto más con pista',
    );
    return '$_temp0';
  }

  @override
  String seeSolutionOf(String question) {
    return 'Ver la solución de $question';
  }

  @override
  String get noAnswer => 'Sin respuesta';

  @override
  String youAnswered(String answer) {
    return 'Respondiste $answer';
  }

  @override
  String get leaveSprintTitle => '¿Abandonar la ronda?';

  @override
  String get leaveSprintBody => 'Esta ronda no contará para tu récord.';

  @override
  String get skip => 'Pasar';

  @override
  String sprintEyebrow(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutos',
      one: '1 minuto',
    );
    return 'Contrarreloj · $_temp0';
  }

  @override
  String get getReady => 'Prepárate';

  @override
  String get autoCheck => 'La respuesta se valida sola al escribirla.';

  @override
  String sprintHeader(String summary) {
    return 'Contrarreloj · $summary';
  }

  @override
  String correctWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'aciertos',
      one: 'acierto',
    );
    return '$_temp0';
  }

  @override
  String get firstBest => 'Primer récord';

  @override
  String newBest(int previous) {
    return 'Nuevo récord (antes $previous)';
  }

  @override
  String bestColon(int score) {
    return 'Récord: $score';
  }

  @override
  String get perMinute => 'por minuto';

  @override
  String skippedWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pasadas',
      one: 'pasada',
    );
    return '$_temp0';
  }

  @override
  String get again => 'Otra vez';

  @override
  String get none => 'Ninguna';

  @override
  String get all => 'Todas';

  @override
  String get freePractice => 'Práctica libre';

  @override
  String get freePracticeInfo =>
      'Los ejercicios de las técnicas que elijas se mezclan.';

  @override
  String get myLevel => 'Mi nivel';

  @override
  String get chooseAtLeastOne => 'Elige al menos una técnica';

  @override
  String startWithTechniques(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count técnicas',
      one: '1 técnica',
    );
    return 'Empezar · $_temp0';
  }

  @override
  String get review => 'Repaso';

  @override
  String get reviewUpToDate => 'Al día. Puedes adelantar uno';

  @override
  String get reviewLocked => 'Aparecerá al completar tu primera lección';

  @override
  String get freePracticeSubtitle => 'Elige técnicas y nivel';

  @override
  String get sprintTitle => 'Contrarreloj';

  @override
  String get sprintInfo => 'Cuentas o técnicas contra el reloj, sin pistas.';

  @override
  String get operations => 'Operaciones';

  @override
  String get level => 'Nivel';

  @override
  String get time => 'Tiempo';

  @override
  String minutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos',
      one: '1 minuto',
    );
    return '$_temp0';
  }

  @override
  String get start => 'Empezar';

  @override
  String get settings => 'Ajustes';

  @override
  String get activity => 'Actividad';

  @override
  String lastWeeks(int weeks) {
    return 'Últimas $weeks semanas';
  }

  @override
  String get techniques => 'Técnicas';

  @override
  String get starsAndNextReview => 'Estrellas y próximo repaso';

  @override
  String get streak => 'Racha';

  @override
  String bestStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return 'Mejor: $_temp0';
  }

  @override
  String get correctTotal => 'Aciertos';

  @override
  String outOfExercises(String count) {
    return 'de $count ejercicios';
  }

  @override
  String get accuracy => 'Precisión';

  @override
  String get withOrWithoutHints => 'con o sin pistas';

  @override
  String get averageTime => 'Tiempo medio';

  @override
  String get perCorrectAnswer => 'por acierto';

  @override
  String sprintChartSubtitle(String summary) {
    return 'Aciertos por ronda · $summary';
  }

  @override
  String get sprintChartEmpty =>
      'Juega tu primera ronda para empezar a medir tu velocidad.';

  @override
  String get sprintChartOneMore =>
      'Una ronda más con la misma configuración y verás aquí tu evolución.';

  @override
  String get notPracticed => 'Sin practicar';

  @override
  String get reviewToday => 'repaso hoy';

  @override
  String get reviewTomorrow => 'repaso mañana';

  @override
  String reviewInDays(int days) {
    return 'repaso en $days días';
  }

  @override
  String get eraseTitle => '¿Borrar todo el progreso?';

  @override
  String get eraseBody =>
      'Se eliminarán las estrellas, los repasos programados, las rachas y los récords. Esta acción no se puede deshacer.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get erase => 'Borrar';

  @override
  String get progressErased => 'Progreso borrado';

  @override
  String get appearance => 'Apariencia';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get language => 'Idioma';

  @override
  String get dailyGoal => 'Objetivo diario';

  @override
  String get dailyGoalInfo => 'Aciertos que quieres sumar cada día.';

  @override
  String get reminder => 'Avisos';

  @override
  String get dailyReminder => 'Recordatorio diario';

  @override
  String reminderOn(String time) {
    return 'A las $time, si ese día aún no has practicado';
  }

  @override
  String get reminderOff => 'Un aviso al día para mantener la racha';

  @override
  String get reminderTime => 'Hora';

  @override
  String get notificationsBlocked =>
      'Las notificaciones de Velox están desactivadas. Puedes activarlas en los ajustes del sistema.';

  @override
  String get vibration => 'Vibración';

  @override
  String get vibrationInfo => 'Al pulsar teclas y al acertar o fallar';

  @override
  String get about => 'Acerca de';

  @override
  String get sourcesAndCredits => 'Fuentes y créditos';

  @override
  String get licenses => 'Licencias';

  @override
  String get licensesInfo =>
      'Código abierto y tipografía Inter (SIL Open Font License)';

  @override
  String get eraseProgress => 'Borrar el progreso';

  @override
  String get sourcesIntro =>
      'Cada lección indica sus fuentes en la primera página; aquí están todas. Los métodos se han reescrito y comprobado uno a uno, y los ejercicios se generan en la propia app.';

  @override
  String get videos => 'Vídeos';

  @override
  String get booksAndResearch => 'Libros e investigación';

  @override
  String get websitesAndMaterials => 'Webs y materiales didácticos';

  @override
  String heatmapLabel(int weeks, int days) {
    return 'Actividad de las últimas $weeks semanas: $days días con aciertos';
  }

  @override
  String get less => 'Menos';

  @override
  String get more => 'Más';

  @override
  String get tapADay => 'Toca un día';

  @override
  String get noPractice => 'Sin práctica';

  @override
  String correctAnswers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aciertos',
      one: '1 acierto',
    );
    return '$_temp0';
  }

  @override
  String trendLabel(int rounds, int last, int best) {
    return 'Evolución de $rounds rondas. Última: $last aciertos. Récord: $best.';
  }

  @override
  String get inLastRound => 'en la última ronda';

  @override
  String correctOn(String date) {
    return 'aciertos · $date';
  }

  @override
  String get emptyAnswer => 'Respuesta vacía';

  @override
  String yourAnswer(String text) {
    return 'Tu respuesta: $text';
  }

  @override
  String get correctAnswer => 'Respuesta correcta';

  @override
  String get correct => 'Correcto';

  @override
  String get deleteKey => 'Borrar';

  @override
  String get decimalKey => 'Coma decimal';

  @override
  String get reminderChannel => 'Recordatorios';

  @override
  String get reminderChannelInfo => 'Un aviso diario para practicar';

  @override
  String get reminderTitle1 => 'Hora de practicar';

  @override
  String get reminderBody1 =>
      'Diez ejercicios de cálculo mental te llevan unos dos minutos.';

  @override
  String get reminderTitle2 => '¿Una ronda contrarreloj?';

  @override
  String get reminderBody2 => 'Un minuto de cuentas para mantener la agilidad.';

  @override
  String get reminderTitle3 => 'Tus repasos te esperan';

  @override
  String get reminderBody3 =>
      'Repasar a intervalos ayuda a no olvidar las técnicas.';

  @override
  String get placementTitle => 'Prueba de nivel';

  @override
  String get placementRowSubtitle =>
      'Unos minutos para saltarte lo que ya sabes';

  @override
  String get placementLink => 'Hacer la prueba de nivel';

  @override
  String get placementIntro =>
      'Una pregunta por técnica, sin pistas. Si la resuelves bien y con soltura, la técnica se da por sabida: no tendrás que hacer su lección y pasará a tus repasos.';

  @override
  String get placementIntroSkip =>
      'Si no conoces una técnica, pulsa «No lo sé» y sigue. Tras dos fallos seguidos en un módulo, la prueba pasa al siguiente.';

  @override
  String placementMaxQuestions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Como mucho, $count preguntas.',
      one: 'Como mucho, 1 pregunta.',
    );
    return '$_temp0';
  }

  @override
  String get placementNoneLeft =>
      'Ya has superado o convalidado todas las técnicas, así que no queda nada que comprobar.';

  @override
  String get dontKnow => 'No lo sé';

  @override
  String get leavePlacementTitle => '¿Salir de la prueba?';

  @override
  String get leavePlacementBody => 'No se guardará ningún resultado.';

  @override
  String get placementResultTitle => 'Tu punto de partida';

  @override
  String placementKnownLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'técnicas que ya dominas',
      one: 'técnica que ya dominas',
    );
    return '$_temp0';
  }

  @override
  String placementStartAt(String title) {
    return 'Empezarás por «$title». Las técnicas que dominas pasan a los repasos y sus lecciones siguen disponibles.';
  }

  @override
  String placementStartFromScratch(String title) {
    return 'Empezarás por el principio, con «$title».';
  }

  @override
  String get placementAllKnown =>
      'Dominas todas las técnicas por las que se ha preguntado. Los repasos se encargarán de mantenerlas.';

  @override
  String get statusKnown => 'La dominas';

  @override
  String get statusSlow => 'Bien, pero despacio';

  @override
  String get statusMissed => 'Por aprender';

  @override
  String get statusNotAsked => 'Sin preguntar';

  @override
  String get placedBadge => 'Convalidada en la prueba de nivel';

  @override
  String get sprintType => 'Tipo';

  @override
  String get kindBasic => 'Cuentas';

  @override
  String get whichTechniques => 'Qué técnicas';

  @override
  String get sourcePracticed => 'Las que he practicado';

  @override
  String get sourceNote => 'Cada técnica sale en el nivel que ya dominas.';

  @override
  String get sourcePracticedEmpty =>
      'Aún no has practicado ninguna técnica, así que saldrán las del módulo 1.';

  @override
  String get sprintSkippedRow => 'La pasaste';

  @override
  String sprintSlowRow(String time) {
    return '$time, de las más lentas';
  }
}
