# Tema Gatito kawaii — Plan de desarrollo
Jira: Epic [NOISY-46](https://fortizfe.atlassian.net/browse/NOISY-46) en el proyecto `NOISY` (sincronizado el 2026-12-11)

## Objetivo
Una quinta mascota para NoisyClass: un gatito kawaii con el mismo estilo,
reglas y cuidado que el Zorrito, el Conejito, el Elefantito y el Pandita.
- Reacciona al ruido igual que las otras mascotas: está feliz y hace gracias
  cuando hay calma, se pone triste y llora con el aviso y se duerme si el
  micro está apagado.
- Se comporta como un gato de verdad: pasea con un pasito ligero y la cola
  alta, y hace gracias de gato.
- Vive en su propio paisaje: los tejados de una ciudad, paseando por lo alto
  de un muro, de día y de noche, con el cielo vivo común.

Fuentes:
- **Usuarios:** docentes en el aula y el grupo de niños que mira la pantalla.
  — fuente: usuario (planes 001–008)
- **Estilo y funcionalidad:** los mismos que las otras mascotas. — fuente:
  usuario (2026-12-11, «todo igual» que el plan 008)
- **Éxito:** el docente elige «Gatito» en el grupo «Mascotas» del selector y
  el grupo ve al gato paseando por el muro con los tejados detrás. Ante el
  ruido se comporta como las otras mascotas. — fuente: usuario (2026-12-11,
  aceptó el desglose)

## Contexto del proyecto
- Continúa los planes 004–008, todo fusionado en `main` (hasta el PR #35).
- Desde el plan 004 hay un registro único de mascotas. Una mascota nueva
  necesita:
  - un valor con `isPet: true` en `BallThemeId`
    (`lib/domain/models/ball_theme_id.dart`). Se guarda por nombre: no se
    renombra ningún valor;
  - una entrada en `Pets` (`lib/ui/pet/pets.dart`), en orden de llegada
    (tras el panda);
  - sus propios ficheros: `lib/domain/<pet>/` (gracias),
    `lib/ui/<pet>/view_models/` (`<Pet>ViewModel`, `<Pet>Pose`) y
    `lib/ui/<pet>/widgets/` (dibujo, painter, vista previa, vista y escena).
- Lo común de las mascotas está en `lib/domain/pet/` (`PetBrain`, `PetSky`,
  `LandscapeLayout`, `petHeight`) y `lib/ui/pet/` (`PetViewModel`, `PetView`,
  `PetLandscape`, `LandscapeScenery`, `LandscapePainter`).
- Ajustes compartidos: `petSize` y `animatedBackground` en `AppSettings`.
- Referencia más cercana: el Pandita (plan 008) y su bosque
  (`lib/ui/panda/widgets/bamboo_scenery.dart`).
- Los colores van como tokens en `lib/ui/core/theme/`, como
  `panda_art_colors` y `panda_landscape_colors`, con tests de contraste.

## HUs
| HU | Título | Prioridad | Clientes | Depende de | Jira |
|----|--------|-----------|----------|------------|------|
| [HU-01](HU-01-tema-gatito.md) | Tema Gatito | P2 | todos | — | [NOISY-47](https://fortizfe.atlassian.net/browse/NOISY-47) |
| [HU-02](HU-02-tejados-de-ciudad.md) | Tejados de ciudad (día, noche y cielo vivo) | P2 | todos | HU-01 | [NOISY-48](https://fortizfe.atlassian.net/browse/NOISY-48) |

«Todos» = web, macOS, Windows, Linux, Android e iOS.

## Orden de ejecución
1. HU-01: el gato, que pasea sobre las montañas del zorro hasta que exista
   su escena.
2. HU-02: los tejados de ciudad.

## Buenas prácticas del plan (aplican a todas las HUs) — fuente: usuario (2026-12-11, «todo igual» que el plan 008)
- **Tests:** Test-First / TDD con la skill `test-first` (rojo, verde,
  refactor), en las capas unit, widget e integration_test. Los tests comunes
  del registro de mascotas cubren al gato sin escribirlos de nuevo.
- **Arquitectura:** skill `flutter-architecture` (View, ViewModel,
  Repository, Service; regla de dependencias; una clase por fichero). Las
  reglas van en Dart puro en `lib/domain/`. SOLID, KISS y YAGNI: lo común a
  las mascotas se comparte, no se copia.
- **Calidad:** `dart format`, `flutter analyze` sin avisos
  (very_good_analysis), cobertura ≥ 80 % y CI en verde (test, integration y
  build × 6). Un PR por HU, con review de `reviewer-agent`.
- **Accesibilidad:** WCAG 2.1 AA (contraste, escalado de texto, Semantics,
  objetivos de 44/48 px). Se respeta el movimiento reducido del sistema y de
  la app. Nunca más de 3 destellos por segundo.
- **Privacidad:** sin red y sin escribir en disco más allá de los ajustes
  (lo comprueban los greps de la CI).
- **Rendimiento:** 60 fps en profile (Android de gama media y Chrome).
- **i18n:** textos en ES y EN (gen-l10n).
- **Diseño:** skills `flutter-design`, `apple-design` y `animate`. Tokens
  solo en `lib/ui/core/theme/`. El usuario aprueba un boceto antes de
  programar (HU-01 y HU-02), y el PR lleva capturas de la app.
- **Licencias:** arte propio dibujado en código, registrado en
  `ASSETS_LICENSES.md`.
- **Documentación:** README (temas) y `specs/` actualizados.

## Fuera de alcance
- Que el gato interactúe con la escena (el ovillo es suyo, no del paisaje).
- Varias mascotas a la vez en el área.
- Tamaño o «Fondo animado» propios del gato: los valores son compartidos.
- Sonidos propios (maullido): el aviso usa los sonidos de HU-04 del plan 001.
- Cambiar el tema por defecto: el Zorrito sigue siéndolo.
- Selector de fondo (los tejados para otra mascota, o al revés).
- Otras variantes de pelaje (gris, calicó, blanco…): solo si se pide.
- Ventanas que parpadean o se encienden y apagan; ciclo día/noche por la
  hora real.

## Decisiones confirmadas
- Animal: gatito kawaii atigrado naranja, con rayas suaves, barriga y hocico
  crema, mejillas rosas y bigotes. — fuente: usuario (2026-12-11)
- Gracias de gato: perseguir un ovillo, lavarse la cara, desperezarse y
  perseguirse la cola. Lavarse la cara es la gracia suave para movimiento
  reducido. — fuente: usuario (2026-12-11)
- El ovillo lo saca el propio gato: no es parte del paisaje. — fuente:
  usuario (2026-12-11, fuera de alcance aprobado)
- Paseo: pasito ligero con la cola alta que se balancea; de media igual de
  rápido que el zorro. — fuente: usuario (2026-12-11)
- Paisaje propio: tejados de ciudad; el gato anda por lo alto de un muro a
  lo ancho, con tejados y chimeneas en capas detrás. Ventanas con luz cálida
  fija de noche. En una HU aparte; hasta que exista, las montañas del zorro.
  — fuente: usuario (2026-12-11)
- Nombre: «Gatito» / «Kitten». — fuente: usuario (2026-12-11)
- Reglas compartidas como el Pandita: tamaño y «Fondo animado» comunes, el
  Zorrito sigue por defecto, sin sonidos propios, prioridad P2. — fuente:
  usuario (2026-12-11)
- Mismas buenas prácticas que el plan 008. — fuente: usuario (2026-12-11)

## Handoff
`architect-agent`, empezando por HU-01.
