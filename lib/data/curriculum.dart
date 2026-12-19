import '../l10n/lang.dart';
import 'models.dart';
import 'techniques/atajos.dart';
import 'techniques/avanzada.dart';
import 'techniques/cuadrados.dart';
import 'techniques/division.dart';
import 'techniques/porcentajes.dart';
import 'techniques/sumas.dart';

final List<Module> modules = [
  Module(
    id: 'sumas',
    number: 1,
    title: T('Sumar y restar', 'Addition and subtraction'),
    description: T('De izquierda a derecha, redondeos y complementos.', 'Left to right, rounding and complements.'),
    hue: 0,
    techniques: [
      sumaIzquierda,
      redondear,
      restarCompensando,
      complementos,
      restarConComplementos,
    ],
  ),
  Module(
    id: 'atajos',
    number: 2,
    title: T('Multiplicar con atajos', 'Multiplication shortcuts'),
    description: T('Por partes, y por 11, 5, 25, 50, 9 y 99.', 'In parts, and by 11, 5, 25, 50, 9 and 99.'),
    hue: 1,
    techniques: [
      multiplicarPorPartes,
      multiplicarPorOnce,
      multiplicarPorCinco,
      multiplicarPorNueve,
    ],
  ),
  Module(
    id: 'cuadrados',
    number: 3,
    title: T('Cuadrados y parejas', 'Squares and pairs'),
    description: T('Cuadrados y productos de números parecidos.', 'Squares and products of similar numbers.'),
    hue: 2,
    techniques: [
      cuadradosEnCinco,
      unidadesQueSumanDiez,
      mismaDecenaTecnica,
      cuadradoDosCifras,
    ],
  ),
  Module(
    id: 'avanzada',
    number: 4,
    title: T('Multiplicación avanzada', 'Advanced multiplication'),
    description: T('En cruz y con el método de la base.', 'Vertically and crosswise, and the base method.'),
    hue: 3,
    techniques: [multiplicacionEnCruz, metodoDeLaBase],
  ),
  Module(
    id: 'division',
    number: 5,
    title: T('Dividir y comprobar', 'Dividing and checking'),
    description: T('Por partes, entre 5 y 25, y la prueba del nueve.', 'In chunks, by 5 and 25, and casting out nines.'),
    hue: 4,
    techniques: [dividirIzquierda, dividirEntreCinco, pruebaDelNueve],
  ),
  Module(
    id: 'proporciones',
    number: 6,
    title: T('Porcentajes y proporciones', 'Percentages and proportions'),
    description: T('Porcentajes, descuentos, IVA y regla de tres.', 'Percentages, discounts, VAT and the rule of three.'),
    hue: 5,
    techniques: [
      porcentajesRapidos,
      darLaVuelta,
      fraccionesPorcentajes,
      quePorcentajeEs,
      descuentosIva,
      precioOriginalTecnica,
      reglaDeTres,
    ],
  ),
];

final List<Technique> allTechniques = [
  for (final m in modules) ...m.techniques,
];

final Map<String, Technique> _byId = {for (final t in allTechniques) t.id: t};
final Map<String, Module> _moduleById = {for (final m in modules) m.id: m};

Technique techniqueById(String id) => _byId[id]!;

Technique? maybeTechnique(String id) => _byId[id];

Module moduleById(String id) => _moduleById[id]!;

Module? maybeModule(String id) => _moduleById[id];

Module moduleOf(Technique t) => _moduleById[t.moduleId]!;
