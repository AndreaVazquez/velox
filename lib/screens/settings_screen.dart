import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../l10n/lang.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

const kVersion = '1.5.1';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmReset(BuildContext context) async {
    final state = AppScope.read(context);
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.eraseTitle),
        content: Text(l.eraseBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            style: TextButton.styleFrom(foregroundColor: c.palette.error),
            child: Text(l.erase),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await state.resetProgress();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.progressErased)),
      );
    }
  }

  Future<void> _setReminders(BuildContext context, bool on) async {
    final allowed = await AppScope.read(context).setRemindersOn(on);
    if (!allowed && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.notificationsBlocked)),
      );
    }
  }

  Future<void> _pickTime(BuildContext context) async {
    final state = AppScope.read(context);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: state.reminderMinutes ~/ 60, minute: state.reminderMinutes % 60),
    );
    if (picked != null) state.setReminderMinutes(picked.hour * 60 + picked.minute);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = context.palette;
    final l = context.l10n;
    final time = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: state.reminderMinutes ~/ 60, minute: state.reminderMinutes % 60),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    return Scaffold(
      body: SafeArea(
        child: Constrained(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: RoundIconButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: l.back,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(height: 18),
              Text(l.settings, style: Txt.display(context)),
              const SizedBox(height: 26),
              Eyebrow(l.appearance),
              const SizedBox(height: 10),
              Segmented<ThemeMode>(
                values: const [ThemeMode.system, ThemeMode.light, ThemeMode.dark],
                selected: state.themeMode,
                labelOf: (m) => switch (m) {
                  ThemeMode.system => l.themeSystem,
                  ThemeMode.light => l.themeLight,
                  ThemeMode.dark => l.themeDark,
                },
                onChanged: state.setThemeMode,
              ),
              const SizedBox(height: 28),
              Eyebrow(l.language),
              const SizedBox(height: 10),
              Segmented<Lang?>(
                values: const [null, Lang.es, Lang.en],
                selected: state.language,
                // Each language is named in itself.
                labelOf: (v) => switch (v) {
                  null => l.themeSystem,
                  Lang.es => 'Español',
                  Lang.en => 'English',
                },
                onChanged: state.setLanguage,
              ),
              const SizedBox(height: 28),
              Eyebrow(l.dailyGoal),
              const SizedBox(height: 10),
              Segmented<int>(
                values: const [10, 20, 30, 50],
                selected: state.dailyGoal,
                labelOf: (g) => '$g',
                onChanged: state.setDailyGoal,
              ),
              const SizedBox(height: 8),
              Text(l.dailyGoalInfo, style: Txt.label(context, 12.5)),
              // Only offered once the notification service is ready on this device.
              if (state.reminders != null) ...[
                const SizedBox(height: 28),
                Eyebrow(l.reminder),
                ListRow(
                  title: l.dailyReminder,
                  subtitle: state.remindersOn ? l.reminderOn(time) : l.reminderOff,
                  trailing: Switch(
                    value: state.remindersOn,
                    onChanged: (v) => _setReminders(context, v),
                  ),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: state.remindersOn
                      ? Column(
                          children: [
                            const Hairline(),
                            ListRow(
                              title: l.reminderTime,
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(time, style: Txt.number(context, 16, weight: FontWeight.w500)),
                                  const SizedBox(width: 4),
                                  Icon(Icons.chevron_right_rounded, color: p.textFaint),
                                ],
                              ),
                              onTap: () => _pickTime(context),
                            ),
                          ],
                        )
                      : const SizedBox(width: double.infinity),
                ),
              ],
              const SizedBox(height: 22),
              Eyebrow(l.navPractice),
              ListRow(
                title: l.vibration,
                subtitle: l.vibrationInfo,
                trailing: Switch(
                  value: state.haptics,
                  onChanged: (v) {
                    state.setHaptics(v);
                    if (v) HapticFeedback.selectionClick();
                  },
                ),
              ),
              const SizedBox(height: 22),
              Eyebrow(l.about),
              ListRow(
                leading: Icon(Icons.menu_book_outlined, color: p.textMuted, size: 21),
                title: l.sourcesAndCredits,
                trailing: Icon(Icons.chevron_right_rounded, color: p.textFaint),
                onTap: () => Navigator.of(context).push(fadeRoute<void>(const SourcesScreen())),
              ),
              const Hairline(indent: 35),
              ListRow(
                leading: Icon(Icons.gavel_rounded, color: p.textMuted, size: 21),
                title: l.licenses,
                subtitle: l.licensesInfo,
                trailing: Icon(Icons.chevron_right_rounded, color: p.textFaint),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: l.appTitle,
                  applicationVersion: kVersion,
                ),
              ),
              const Hairline(indent: 35),
              ListRow(
                leading: Icon(Icons.delete_outline_rounded, color: p.error, size: 21),
                title: l.eraseProgress,
                titleColor: p.error,
                onTap: () => _confirmReset(context),
              ),
              const SizedBox(height: 28),
              Center(
                child: Text(
                  '${l.appTitle} $kVersion',
                  style: Txt.label(context, 12).copyWith(color: p.textFaint),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Source {
  const _Source(this._title, this._author, [this.url]);

  final T _title;
  final T _author;
  final String? url;

  String get title => _title.v;
  String get author => _author.v;
}

const _videos = [
  _Source(T('How to Calculate Faster than a Calculator · Mental Math #1'), T('Brain Station'),
      'https://www.youtube.com/watch?v=1wAr2Kbe-GM'),
  _Source(T('How to Calculate Faster than a Calculator · Mental Math #2'), T('Brain Station'),
      'https://www.youtube.com/watch?v=YllkyKiQMS8'),
  _Source(T('How to Calculate Faster than a Calculator (método de la base)', 'How to Calculate Faster than a Calculator (base method)'), T('Brain Station'),
      'https://www.youtube.com/watch?v=1UnKiN7IrOE'),
  _Source(T('Square any 2 digit number in 3 seconds'), T('Brain Station'),
      'https://www.youtube.com/watch?v=BgcFDGOWANg'),
  _Source(T('Fastest Method To Multiply Two Numbers'), T('Brain Station'),
      'https://www.youtube.com/watch?v=KqjRD9dlDf0'),
  _Source(T('Mental Addition and Subtraction Tips'), T('Arthur Benjamin · The Great Courses'),
      'https://www.youtube.com/watch?v=Q2D8pp9lzgQ'),
  _Source(T('Lightning calculation and other «mathemagic»', 'Lightning calculation and other "mathemagic"'), T('Arthur Benjamin · TED'),
      'https://www.youtube.com/watch?v=M4vqr3_ROIk'),
  _Source(T('Faster than a calculator'), T('Arthur Benjamin · TEDxOxford'),
      'https://www.youtube.com/watch?v=e4PTvXtz4GM'),
  _Source(T('Calcula más rápido que una calculadora'), T('Matemáticas con Juan'),
      'https://www.youtube.com/watch?v=L7iRlOnEdZc'),
  _Source(T('Sumas y restas. Cálculo mental'), T('Matemáticas con Juan'),
      'https://www.youtube.com/watch?v=UlF8-zO2SsA'),
  _Source(T('Cómo multiplicar números de dos cifras'), T('Matemáticas con Juan'),
      'https://www.youtube.com/watch?v=kpcHOBGhm-o'),
  _Source(T('Cómo multiplicar en 3 segundos'), T('Profe Nicolos'),
      'https://www.youtube.com/watch?v=M3u7yWoNqSA'),
  _Source(T('Multiply in 3 seconds'), T('alfonsoeducador'), 'https://www.youtube.com/watch?v=UFLG6eEJvEU'),
  _Source(T('Fast Vedic Mental Math Tricks · Multiplication 01'), T('Don’t Memorise'),
      'https://www.youtube.com/watch?v=lt1FY6jlgmY'),
  _Source(T('El método Trachtenberg para cálculos aritméticos rápidos'), T('Easy learning with Mario'),
      'https://www.youtube.com/watch?v=5-LvW-G5L_c'),
  _Source(T('Easy Subtraction Trick'), T('Akash Vukoti'), 'https://www.youtube.com/watch?v=3zXXFwHqlhg'),
];

const _reading = [
  _Source(T('Secrets of Mental Math'), T('Arthur Benjamin y Michael Shermer', 'Arthur Benjamin and Michael Shermer')),
  _Source(T('The Trachtenberg Speed System of Basic Mathematics'), T('Jakow Trachtenberg')),
  _Source(
    T('Regla de tres simple directa: avatares de un algoritmo'),
    T('Gilberto Obando Zapata (2018), Cuadernos de Investigación y Formación en Educación Matemática'),
    'https://funes.uniandes.edu.co/wp-content/uploads/tainacan-items/32454/1177044/Obando2018Regla.pdf',
  ),
  _Source(
    T('Práctica espaciada e intercalada en matemáticas', 'Spaced and interleaved mathematics practice'),
    T('Doug Rohrer y Marissa Hartwig', 'Doug Rohrer and Marissa Hartwig'),
    'https://www.unh.edu/teaching-learning-resource-hub/sites/default/files/media/2023-06/'
        'itow-spaced-and-interleaved-mathematics-practice-rohrer-hartwig.pdf',
  ),
];

const _web = [
  _Source(T('Percentages without a calculator (10 % y 1 %)', 'Percentages without a calculator (10% and 1%)'), T('Open University · OpenLearn'),
      'https://www.open.edu/openlearn/mod/oucontent/view.php?id=91004&section=8.1'),
  _Source(T('Equivalencies between fractions, decimals and percentages'), T('Open University · OpenLearn'),
      'https://www.open.edu/openlearn/mod/oucontent/view.php?id=84737&section=6'),
  _Source(T('Prealgebra, 6.1 Understand Percent'), T('OpenStax'),
      'https://openstax.org/books/prealgebra/pages/6-1-understand-percent'),
  _Source(T('How to quickly calculate percentages'), T('Jason Marshall · Scientific American'),
      'https://www.scientificamerican.com/article/how-to-quickly-calculate-percentages/'),
  _Source(T('This incredibly simple math trick is blowing people\'s minds'), T('ScienceAlert'),
      'https://www.sciencealert.com/this-incredibly-simple-math-trick-is-blowing-people-s-minds-on-twitter'),
  _Source(T('How to calculate an original amount using reverse percentages'), T('Maths at Home'),
      'https://mathsathome.com/?p=2285'),
  _Source(T('Calculadora para sumar o quitar IVA'), T('Banco Santander'),
      'https://www.bancosantander.es/empresas/cuentas-tesoreria/calculadora-iva'),
  _Source(T('Tipos impositivos de IVA'), T('Agencia Tributaria', 'Agencia Tributaria (Spain)'),
      'https://sede.agenciatributaria.gob.es/static_files/Sede/Tema/IVA/IVA_reperc/Tipos_IVA_2026_26_02_2026.pdf'),
  _Source(T('Pensamiento proporcional'), T('SEP México · Nueva Escuela Mexicana', 'SEP Mexico · Nueva Escuela Mexicana'),
      'https://nuevaescuelamexicana.sep.gob.mx/contenido/coleccion/pensamiento-proporcional/'),
  _Source(T('Regla de tres simple, paso a paso'), T('iProfesional'),
      'https://www.iprofesional.com/actualidad/335458-regla-de-tres-simple-paso-a-paso-para-resolver-el-calculo'),
  _Source(T('Fast Arithmetic Tips'), T('Alexander Bogomolny · cut-the-knot.org'),
      'https://www.cut-the-knot.org/arithmetic/rapid/rapid.shtml'),
  _Source(T('Mental math tricks for multiplying by 5, 9, 11 and 25'), T('Mathnasium'),
      'https://www.mathnasium.com/math-centers/tuskawilla/news/mental-multiplication-shortcuts'),
  _Source(T('Chunking (division)'), T('Wikipedia'), 'https://en.wikipedia.org/wiki/Chunking_(division)'),
];

class SourcesScreen extends StatelessWidget {
  const SourcesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Constrained(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: RoundIconButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: l.back,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(height: 18),
              Text(l.sources, style: Txt.display(context)),
              const SizedBox(height: 10),
              Text(l.sourcesIntro, style: Txt.muted(context, 14.5)),
              const SizedBox(height: 26),
              Eyebrow(l.videos),
              const SizedBox(height: 8),
              for (final s in _videos) _SourceTile(source: s, icon: Icons.play_circle_outline_rounded),
              const SizedBox(height: 22),
              Eyebrow(l.booksAndResearch),
              const SizedBox(height: 8),
              for (final s in _reading) _SourceTile(source: s, icon: Icons.menu_book_outlined),
              const SizedBox(height: 22),
              Eyebrow(l.websitesAndMaterials),
              const SizedBox(height: 8),
              for (final s in _web) _SourceTile(source: s, icon: Icons.public_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

class _SourceTile extends StatelessWidget {
  const _SourceTile({required this.source, required this.icon});

  final _Source source;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 18, color: p.textFaint),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(source.title, style: Txt.title(context, 14.5)),
                const SizedBox(height: 2),
                Text(source.author, style: Txt.label(context, 12.5)),
                if (source.url != null)
                  SelectableText(
                    source.url!,
                    style: Txt.label(context, 11.5).copyWith(color: p.accent),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
