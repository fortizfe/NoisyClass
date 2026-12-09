# Tema Elefantito kawaii — Plan de desarrollo
Jira: Epic [NOISY-24](https://fortizfe.atlassian.net/browse/NOISY-24) en el proyecto `NOISY` (sincronizado el 2026-12-09)

## Objetivo
Una tercera mascota para NoisyClass: un elefantito kawaii, con el mismo estilo,
reglas y cuidado que el Zorrito y el Conejito. Y, de paso, dejar la app lista
para N mascotas: añadir la siguiente no debe obligar a tocar la pantalla, el
selector, los ajustes ni los tests uno a uno.
- El elefantito reacciona al ruido como las otras mascotas: feliz y haciendo
  gracias en calma, triste y llorando con el aviso, dormido sin micro.
- Es un elefante de verdad: paso pesado con balanceo y gracias de elefante.
- Vive en su propio paisaje: una sabana con charca, de día y de noche, con el
  cielo vivo común.
- El selector de temas se ordena en dos grupos, «Mascotas» primero y «Bolas»
  después, para que crezca bien con más mascotas.

Fuentes:
- **Usuarios:** docentes en el aula y el grupo de niños que mira la pantalla.
  — fuente: usuario (planes 001–003)
- **Estilo y funcionalidad:** los mismos que las otras mascotas. — fuente:
  usuario (2026-12-09)
- **N mascotas:** el desarrollo debe tener en cuenta que habrá N mascotas. —
  fuente: usuario (2026-12-09)
- **Éxito:** el docente elige «Elefantito» en el grupo «Mascotas» del
  selector y el grupo ve al elefante paseando por su sabana, con el mismo
  comportamiento ante el ruido; una mascota futura se añade con sus propios
  ficheros y una entrada en el registro de mascotas. — fuente: usuario
  (2026-12-09, aceptó el desglose)

## Contexto del proyecto
- Continúa `.hu/003-conejito/`, todo fusionado en `main` (PR #20 y #21).
- Lo común de las mascotas ya está separado:
  - dominio en `lib/domain/pet/` (`PetBrain<T>`, `PetSadness`, `petHeight`,
    `PetSky`, `LandscapeLayout`);
  - UI en `lib/ui/pet/` (`PetViewModel<T>`, `PetView`, `PetLandscape`,
    `LandscapeScenery`, `LandscapePainter`).
- Lo que hoy se repite por cada mascota (lo que el registro debe resolver):
  - `BallThemeId` en `lib/domain/models/ball_theme_id.dart` (`isPet`);
  - el `switch` de `lib/ui/main/widgets/main_screen.dart`;
  - un `Provider` por mascota en `lib/app/dependencies.dart`;
  - una tarjeta por mascota en `lib/ui/settings/widgets/theme_picker.dart`;
  - `test/helpers/pump_app.dart`;
  - `NOISYCLASS_PET` en `integration_test/pet_*_test.dart`.
- Ajustes compartidos por las mascotas: `petSize` (`nc.foxSize`) y
  `animatedBackground` en `AppSettings`.

## HUs
| HU | Título | Prioridad | Clientes | Depende de | Jira |
|----|--------|-----------|----------|------------|------|
| [HU-01](HU-01-selector-en-grupos.md) | Selector de temas en dos grupos: «Mascotas» y «Bolas» | P2 | todos | — | [NOISY-25](https://fortizfe.atlassian.net/browse/NOISY-25) |
| [HU-02](HU-02-tema-elefantito.md) | Tema Elefantito (con el registro de mascotas) | P2 | todos | HU-01 | [NOISY-26](https://fortizfe.atlassian.net/browse/NOISY-26) |
| [HU-03](HU-03-sabana-con-charca.md) | Sabana con charca (día, noche y cielo vivo) | P2 | todos | HU-02 | [NOISY-27](https://fortizfe.atlassian.net/browse/NOISY-27) |

"Todos" = web, macOS, Windows, Linux, Android e iOS.

## Orden de ejecución
1. HU-01: el selector en grupos, ya con el zorro y el conejo.
2. HU-02: el registro de mascotas (primer paso) y el elefantito, sobre las
   montañas del zorro mientras no exista su sabana.
3. HU-03: la sabana con charca.

## Buenas prácticas del plan (aplican a todas las HUs) — fuente: usuario (2026-12-09, «todo igual» que los planes 001–003)
- **Tests:** Test-First / TDD con la skill `test-first`: rojo, verde,
  refactor. Capas unit, widget e integration_test.
- **Arquitectura:** skill `flutter-architecture` (View, ViewModel,
  Repository, Service; regla de dependencias; una clase por fichero). Las
  reglas van en Dart puro en `lib/domain/`. SOLID, KISS y YAGNI: lo común a
  las mascotas se comparte, no se copia.
- **Calidad:** `dart format`, `flutter analyze` sin avisos
  (very_good_analysis), cobertura ≥ 80 % y CI en verde (test, integration y
  build × 6). Un PR por HU con review de `reviewer-agent`.
- **Accesibilidad:** WCAG 2.1 AA (contraste, escalado de texto, Semantics,
  objetivos de 44/48 px). Movimiento reducido del sistema y de la app. Nunca
  más de 3 destellos por segundo.
- **Privacidad:** sin red y sin disco más allá de los ajustes (CI greps).
- **Rendimiento:** 60 fps en profile (Android de gama media y Chrome).
- **i18n:** textos en ES y EN (gen-l10n).
- **Diseño:** `flutter-design`, `apple-design` y `animate`. Tokens solo en
  `lib/ui/core/theme/`. Boceto aprobado por el usuario antes de programar
  (HU-02 y HU-03) y capturas de la app en el PR.
- **Licencias:** arte propio dibujado en código, registrado en
  `ASSETS_LICENSES.md`.
- **Documentación:** README (temas) y `specs/` actualizados.

## Fuera de alcance
- Varias mascotas a la vez en el área: si un personaje se queda corto en pizarras grandes.
- Tamaño o «Fondo animado» distintos por mascota: descartado (valores compartidos).
- Sonidos propios del elefante: el aviso usa los sonidos de HU-04 del plan 001.
- Cambiar el tema por defecto: el Zorrito sigue siéndolo.
- Selector de fondo (la sabana para otra mascota, o viceversa): si se pide.
- Que el agua de la trompa interactúe con el paisaje (charca, flores): si el elefante se queda corto como juguete.
- Cargar mascotas como plugins o desde fuera de la app: las mascotas siguen siendo código de la app.

## Decisiones confirmadas
- Animal: elefantito kawaii gris azulado pastel, con el interior de las
  orejas y las mejillas rosas. — fuente: usuario (2026-12-09)
- Gracias propias de elefante: rociar agua con la trompa, aletear las orejas,
  ponerse a dos patas con la trompa arriba y saludar con la trompa (la suave,
  para movimiento reducido). — fuente: usuario (2026-12-09)
- Paso pesado con balanceo del cuerpo y de la trompa, sin despegarse del
  suelo; de media igual de rápido que el zorro. — fuente: usuario (2026-12-09)
- Paisaje propio: sabana con charca. Hasta que exista (HU-03), las montañas
  del zorro. — fuente: usuario (2026-12-09)
- N mascotas: un registro único de mascotas como primer paso de la HU del
  elefante, no una HU aparte. — fuente: usuario (2026-12-09)
- Selector en dos grupos con título, «Mascotas» primero y «Bolas» después;
  las mascotas en orden de llegada. — fuente: usuario (2026-12-09)
- Nombre «Elefantito» / «Little elephant». Prioridad P2. — fuente: usuario
  (2026-12-09)
- Tamaño y «Fondo animado» compartidos; el Zorrito sigue por defecto; sin
  sonidos propios; mismas buenas prácticas; sincronizar con Jira `NOISY`. —
  fuente: usuario (2026-12-09)

## Handoff
`architect-agent`, empezando por HU-01.
