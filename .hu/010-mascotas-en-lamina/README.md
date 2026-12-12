# Mascotas en lámina — Plan de desarrollo
Jira: Epic [NOISY-49](https://fortizfe.atlassian.net/browse/NOISY-49) en el proyecto `NOISY` (sincronizado el 2026-12-12)

## Objetivo
Un formato propio de láminas de mascota para NoisyClass, «NoisyClass Pet
Sheet v1», inspirado en el de las mascotas de Codex pero con los estados que
necesita la app. Sirve para crear mascotas nuevas sin escribir su lógica en
la app.
- **Formato y herramientas:** una especificación, un validador y un
  exportador que convierte una mascota dibujada en código en su lámina.
- **Skill:** una skill del repositorio que guía la creación de una mascota de
  principio a fin y deja todo listo para un PR.
- **Motor y primera mascota:** un motor de láminas en la app que reproduce
  cualquier lámina válida. Lo estrena el «Pingüinito», creado con la skill,
  con su propio paisaje, la banquisa polar.

Fuentes:
- **Usuarios:** docentes en el aula y el grupo de niños que mira la pantalla,
  en la app; quien crea mascotas (desarrollo), en el formato y la skill. —
  fuente: usuario (planes 001–009; 2026-12-12)
- **Por qué ahora:** tras investigar las mascotas de Codex, el usuario quiere
  un estándar propio con los gestos y movimientos de NoisyClass. — fuente:
  usuario (2026-12-12)
- **Éxito:** con la skill se crea el pingüino y su lámina pasa el validador.
  El docente elige «Pingüinito» en el selector y el grupo lo ve pasear por la
  banquisa y comportarse ante el ruido como las otras mascotas. — fuente:
  usuario (2026-12-12, aceptó el desglose)

## Contexto del proyecto
- Continúa los planes 004–009, todo fusionado en `main` (hasta el PR #37).
- Hay un registro único de mascotas: `BallThemeId` (`isPet`, se guarda por
  nombre) y `Pets` (`lib/ui/pet/pets.dart`). Lo común está en `PetViewModel`,
  `PetView`, `PetLandscape` y `LandscapeScenery`.
- Las cinco mascotas actuales (zorro, conejo, elefante, panda y gato) se
  dibujan en código con posturas, que es lo que permite exportarlas a lámina.
- Precedente de arte generado desde código con una herramienta:
  `tool/generate_app_icon.dart`.
- Assets: `pubspec.yaml` ya incluye imágenes y sonidos, y cada uno va en
  `ASSETS_LICENSES.md` (origen, licencia y fecha).
- Formato de Codex de referencia: lámina de 8 × 9 celdas de 192 × 208,
  `pet.json` con `id`, `displayName`, `description` y `spritesheetPath`
  (skill `hatch-pet` de `openai/skills`, Apache-2.0).

## HUs
| HU | Título | Prioridad | Clientes | Depende de | Jira |
|----|--------|-----------|----------|------------|------|
| [HU-01](HU-01-formato-de-lamina.md) | Formato «NoisyClass Pet Sheet v1»: especificación, validador y exportador | P2 | herramientas de desarrollo | — | [NOISY-50](https://fortizfe.atlassian.net/browse/NOISY-50) |
| [HU-02](HU-02-skill-crear-mascota.md) | Skill «crear mascota» (dibujada en código y exportada) | P2 | repositorio (Claude Code) | HU-01 | [NOISY-51](https://fortizfe.atlassian.net/browse/NOISY-51) |
| [HU-03](HU-03-tema-pinguinito.md) | Tema «Pingüinito» desde su lámina (motor de láminas) | P2 | todos | HU-02 | [NOISY-52](https://fortizfe.atlassian.net/browse/NOISY-52) |
| [HU-04](HU-04-banquisa-polar.md) | Banquisa polar (día, noche y cielo vivo) | P2 | todos | HU-03 | [NOISY-53](https://fortizfe.atlassian.net/browse/NOISY-53) |

«Todos» = web, macOS, Windows, Linux, Android e iOS.

## Orden de ejecución
1. HU-01: el formato, su validador y el exportador, probados con la lámina
   del Gatito.
2. HU-02: la skill, que usa el formato y el exportador.
3. HU-03: el motor de láminas en la app y el Pingüinito, creado con la
   skill. Pasea sobre las montañas del zorro hasta HU-04.
4. HU-04: la banquisa polar.

## Buenas prácticas del plan (aplican a todas las HUs) — fuente: usuario (2026-12-12, «todo igual» que los planes 008 y 009)
- **Tests:** Test-First / TDD con la skill `test-first` (rojo, verde,
  refactor), en las capas unit, widget e integration_test. Los tests comunes
  del registro de mascotas cubren al pingüino sin escribirlos de nuevo.
- **Arquitectura:** skill `flutter-architecture` (View, ViewModel,
  Repository, Service; regla de dependencias; una clase por fichero). Las
  reglas van en Dart puro en `lib/domain/`. SOLID, KISS y YAGNI.
- **Calidad:** `dart format`, `flutter analyze` sin avisos
  (very_good_analysis), cobertura ≥ 80 % y CI en verde (test, integration y
  build × 6). Un PR por HU, con review de `reviewer-agent`.
- **Accesibilidad:** WCAG 2.1 AA (contraste, Semantics, objetivos de
  44/48 px). Movimiento reducido del sistema y de la app. Nunca más de 3
  destellos por segundo.
- **Privacidad:** sin red y sin escribir en disco más allá de los ajustes
  (lo comprueban los greps de la CI). Las láminas van incluidas en la app.
- **Rendimiento:** 60 fps en profile (Android de gama media y Chrome).
- **i18n:** textos en ES y EN (gen-l10n).
- **Diseño:** skills `flutter-design`, `apple-design` y `animate`. Tokens
  solo en `lib/ui/core/theme/`. El usuario aprueba un boceto antes de dibujar
  (el pingüino en HU-03 y la banquisa en HU-04), y el PR lleva capturas.
- **Licencias:** arte propio, registrado en `ASSETS_LICENSES.md`.
- **Documentación:** README, `specs/` y la especificación del formato.

## Fuera de alcance
- Exportar láminas al formato de Codex e importar mascotas del usuario
  (descartado por ahora). — fuente: usuario (2026-12-12)
- Crear mascotas con IA o dibujadas a mano: la skill solo cubre «dibujada en
  código y exportada». — fuente: usuario (2026-12-12)
- Pasar a lámina las mascotas que ya se dibujan en código.
- Selector de paisaje, o la banquisa para otras mascotas.
- Sonidos propios del pingüino; cambiar el tema por defecto (sigue el
  Zorrito).

## Decisiones confirmadas
- Formato propio «NoisyClass Pet Sheet v1»: `pet.json` + lámina; celda
  declarada en el manifiesto, 384 × 416 por defecto (el doble que Codex);
  imágenes PNG y WebP. — fuente: usuario (2026-12-12)
- Estados: `walk` (mira a la derecha; la app la refleja), `idle` (su primer
  fotograma es la imagen fija del movimiento reducido), `sad-enter` → `sad`
  (`sad-exit` opcional; si falta, `sad-enter` al revés), `sleep-enter` →
  `sleep` (las «z» las dibuja la app) y de 2 a 4 gracias de una vez, una
  marcada como suave. El temblor del aviso lo hace la app. — fuente: usuario
  (2026-12-12)
- La lámina de referencia del Gatito se genera en los tests; no va en la
  app. — fuente: usuario (2026-12-12)
- La skill vive en el repositorio (`.claude/skills/`) y cubre el camino
  «dibujada en código y exportada». Entrega boceto, código de dibujo fuera de
  `lib/`, lámina y manifiesto validados, entrada en `ASSETS_LICENSES.md` y
  hoja de contacto. Registrar la mascota en la app queda fuera. — fuente:
  usuario (2026-12-12)
- La primera mascota de lámina es nueva y se crea con la skill: un pingüino
  kawaii, «Pingüinito» / «Little penguin». — fuente: usuario (2026-12-12)
- Pingüino azul pizarra y blanco, con pico y patas naranjas y mejillas rosas.
  Anda balanceándose. Gracias: deslizarse sobre la barriga, aletear, saludar
  con el ala (la suave) y saltito con giro. — fuente: usuario (2026-12-12)
- Paisaje propio, la banquisa polar, en una HU aparte. — fuente: usuario
  (2026-12-12)
- Si una lámina no se puede cargar, se ve el paisaje sin mascota (también
  mientras se decodifica). — fuente: usuario (2026-12-12)
- Mismas reglas que los planes 008 y 009, P2 y sincronización con Jira en
  NOISY. — fuente: usuario (2026-12-12)

## Handoff
`architect-agent`, empezando por HU-01.
