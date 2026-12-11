# Tema Pandita kawaii — Plan de desarrollo
Jira: Epic [NOISY-43](https://fortizfe.atlassian.net/browse/NOISY-43) en el proyecto `NOISY` (sincronizado el 2026-12-10)

## Objetivo
Una cuarta mascota para NoisyClass: un panda kawaii con el mismo estilo,
reglas y cuidado que el Zorrito, el Conejito y el Elefantito.
- Reacciona al ruido igual que las otras mascotas: está feliz y hace gracias
  cuando hay calma, se pone triste y llora con el aviso y se duerme si el
  micro está apagado.
- Se comporta como un panda de verdad: camina con un contoneo torpe y hace
  gracias de panda.
- Vive en su propio paisaje: un bosque de bambú, de día y de noche, con el
  cielo vivo común.

Fuentes:
- **Usuarios:** docentes en el aula y el grupo de niños que mira la pantalla.
  — fuente: usuario (planes 001–007)
- **Estilo y funcionalidad:** los mismos que las otras mascotas. — fuente:
  usuario (2026-12-10)
- **Éxito:** el docente elige «Pandita» en el grupo «Mascotas» del selector y
  el grupo ve al panda paseando por su bosque de bambú. Ante el ruido se
  comporta como las otras mascotas. — fuente: usuario (2026-12-10, aceptó
  el desglose)

## Contexto del proyecto
- Continúa los planes 004–007, todo fusionado en `main` (hasta el PR #33).
- Desde el plan 004 hay un registro único de mascotas. Una mascota nueva
  necesita:
  - un valor con `isPet: true` en `BallThemeId`
    (`lib/domain/models/ball_theme_id.dart`). Se guarda por nombre: no se
    renombra ningún valor;
  - una entrada en `Pets` (`lib/ui/pet/pets.dart`), en orden de llegada;
  - sus propios ficheros: `lib/domain/<pet>/` (gracias),
    `lib/ui/<pet>/view_models/` (`<Pet>ViewModel`, `<Pet>Pose`) y
    `lib/ui/<pet>/widgets/` (dibujo, painter, vista previa, vista y escena).
- Lo común de las mascotas está en dos sitios:
  - dominio en `lib/domain/pet/` (`PetBrain`, `PetSky`, `LandscapeLayout`,
    `petHeight`);
  - UI en `lib/ui/pet/` (`PetViewModel`, `PetView`, `PetLandscape`,
    `LandscapeScenery`, `LandscapePainter`).
- Ajustes compartidos: `petSize` y `animatedBackground` en `AppSettings`.
- Referencia más cercana: el Elefantito (plan 004, HU-02 y HU-03) y la
  sabana (`lib/ui/elephant/widgets/savanna_scenery.dart`).
- Los colores van como tokens en `lib/ui/core/theme/`, como
  `elephant_art_colors` y `elephant_landscape_colors`, que tienen tests de
  contraste.

## HUs
| HU | Título | Prioridad | Clientes | Depende de | Jira |
|----|--------|-----------|----------|------------|------|
| [HU-01](HU-01-tema-pandita.md) | Tema Pandita | P2 | todos | — | [NOISY-44](https://fortizfe.atlassian.net/browse/NOISY-44) |
| [HU-02](HU-02-bosque-de-bambu.md) | Bosque de bambú (día, noche y cielo vivo) | P2 | todos | HU-01 | [NOISY-45](https://fortizfe.atlassian.net/browse/NOISY-45) |

«Todos» = web, macOS, Windows, Linux, Android e iOS.

## Orden de ejecución
1. HU-01: el panda, que pasea sobre las montañas del zorro hasta que exista
   su bosque.
2. HU-02: el bosque de bambú.

## Buenas prácticas del plan (aplican a todas las HUs) — fuente: usuario (2026-12-10, «todo igual» que los planes 001–007)
- **Tests:** Test-First / TDD con la skill `test-first` (rojo, verde,
  refactor), en las capas unit, widget e integration_test. Los tests comunes
  del registro de mascotas cubren al panda sin escribirlos de nuevo.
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
- Que el panda arranque bambú del paisaje o interactúe con la escena: solo si
  el panda se queda corto como juguete.
- Varias mascotas a la vez en el área: solo si un personaje se queda corto en
  pizarras grandes.
- Tamaño o «Fondo animado» propios del panda: descartado (los valores son
  compartidos).
- Sonidos propios del panda: el aviso usa los sonidos de HU-04 del plan 001.
- Cambiar el tema por defecto: el Zorrito sigue siéndolo.
- Selector de fondo (el bosque para otra mascota, o al revés): solo si se
  pide.
- Panda rojo u otras variantes de color: solo si se pide.

## Decisiones confirmadas
- Animal: panda kawaii clásico, blanco y negro suavizado (el negro pasa a
  gris carbón cálido), con mejillas rosas. — fuente: usuario (2026-12-10)
- Gracias de panda: comer bambú, voltereta, tumbarse panza arriba y saludar
  con la pata. El saludo es la gracia suave para movimiento reducido. —
  fuente: usuario (2026-12-10)
- Paseo: contoneo torpe que lo balancea de lado a lado, sin despegarse del
  suelo. De media va igual de rápido que el zorro. — fuente: usuario
  (2026-12-10)
- Paisaje propio: un bosque de bambú (colinas verdes suaves, cañas de bambú
  en varias capas, rocas y matas), en una HU aparte. Hasta que exista, las
  montañas del zorro. — fuente: usuario (2026-12-10, aceptó el desglose)
- En «comer bambú» el panda saca su propio tallo: no lo arranca del paisaje
  y la gracia no depende de él. — fuente: usuario (2026-12-10)
- Nombre: «Pandita» / «Little panda». — fuente: usuario (2026-12-10)
- Reglas compartidas como el Elefantito: tamaño y «Fondo animado» comunes,
  el Zorrito sigue por defecto, sin sonidos propios, prioridad P2. —
  fuente: usuario (2026-12-10)
- Mismas buenas prácticas que los planes 001–007. — fuente: usuario
  (2026-12-10)

## Handoff
`architect-agent`, empezando por HU-01.
