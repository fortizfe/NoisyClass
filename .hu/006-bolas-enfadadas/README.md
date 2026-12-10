# Bolas enfadadas mientras dura el ruido — Plan de desarrollo
Jira: Epic [NOISY-31](https://fortizfe.atlassian.net/browse/NOISY-31) en el proyecto `NOISY` (sincronizado el 2026-12-10)

## Objetivo
Que los temas de bolas reaccionen al ruido igual que los de mascotas. Hoy las
bolas se enfadan solo 2 s cuando salta un aviso, aunque el ruido siga. Con
este plan, cuando salta el aviso las bolas ponen cara de enfado (con las
cejas) y la mantienen hasta que el ruido vuelve a estar por debajo del umbral.

Fuentes:
- **Usuarios:** docentes en el aula y el grupo de niños que mira la pantalla.
  — fuente: usuario (planes 001–005)
- **Regla:** la misma que la tristeza de las mascotas. Empieza cuando salta el
  aviso y acaba cuando el nivel lleva 1 s seguido por debajo del umbral.
  — fuente: usuario (2026-12-10)
- **Éxito:** con ruido sostenido por encima del umbral, el grupo ve las bolas
  enfadadas todo el rato. Vuelven a la calma 1 s después de que baje el ruido.
  — fuente: usuario (2026-12-10, aceptó el desglose)

## Contexto del proyecto
- Continúa `.hu/005-estrellas/`, todo fusionado en `main` (PR #25–#27).
- Bolas: `PlaygroundViewModel.react()`
  (`lib/ui/playground/view_models/playground_view_model.dart`). Pone
  `BallMood.angry` durante `MotionTokens.alertMessage` (2 s), hace saltar a
  las bolas y temblar la zona. `AlertViewModel._fire()` la llama en cada
  aviso, sea cual sea el tema activo.
- Mascotas: `PetSadness` (`lib/domain/pet/pet_sadness.dart`, Dart puro).
  Se ponen tristes con `alertFired()` y vuelven a estar contentas tras
  `recoverySeconds` = 1 s seguido bajo el umbral. Nunca se ponen tristes con
  el aviso apagado o sin escuchar. `reset()` se llama al aparecer en
  pantalla, para olvidar los avisos que no vieron.
- La regla de «por encima del umbral» es única: `isOverThreshold`
  (`lib/domain/alert/over_threshold.dart`).
- Dibujo: cada `BallSkin` pinta `calm` y `angry`. Colores, Números y Caras
  usan `paintAngryBrows`; Ojos usa un párpado oblicuo y una pupila más
  pequeña (`lib/ui/playground/skins/`).
- El playground duerme cuando las bolas están quietas en silencio, para no
  gastar frames (`awake`).

## HUs
| HU | Título | Prioridad | Clientes | Depende de | Jira |
|----|--------|-----------|----------|------------|------|
| [HU-01](HU-01-bolas-enfadadas-mientras-dura-el-ruido.md) | Las bolas siguen enfadadas mientras dura el ruido | P2 | todos | — | [NOISY-32](https://fortizfe.atlassian.net/browse/NOISY-32) |
| [HU-02](HU-02-mascotas-tristes-al-cambiar-de-layout.md) | La mascota sigue triste al cambiar de layout | P2 | todos | HU-01 | [NOISY-33](https://fortizfe.atlassian.net/browse/NOISY-33) |

"Todos" = web, macOS, Windows, Linux, Android e iOS.

## Orden de ejecución
1. HU-01.
2. HU-02: el mismo arreglo del cambio de layout para las mascotas (salió en la revisión del PR #28).

## Buenas prácticas del plan (aplican a todas las HUs) — fuente: usuario (2026-12-10, «todo igual» que los planes 001–005)
- **Tests:** Test-First / TDD con la skill `test-first`: rojo, verde,
  refactor. Capas unit, widget e integration_test. El tiempo se inyecta (dt
  o `fake_async`): ningún test espera segundos reales.
- **Arquitectura:** skill `flutter-architecture` (View, ViewModel,
  Repository, Service; regla de dependencias; una clase por fichero). La
  regla del enfado va en Dart puro en `lib/domain/`; se reutiliza o se
  comparte la de las mascotas, sin duplicarla. SOLID, KISS y YAGNI.
- **Calidad:** `dart format`, `flutter analyze` sin avisos
  (very_good_analysis), cobertura ≥ 80 % y CI en verde (test, integration y
  build × 6). Un PR por HU con revisión de `reviewer-agent`.
- **Accesibilidad:** WCAG 2.1 AA. El enfado sigue siendo un cambio de forma,
  nunca solo de color. Se respeta el movimiento reducido del sistema y de la
  app.
- **Privacidad:** sin red y sin disco (CI greps).
- **Rendimiento:** 60 fps en profile. Mantener la cara no obliga a simular
  frames de más: el playground puede dormir con las bolas quietas aunque
  estén enfadadas, y repinta cuando cambia el humor.
- **Documentación:** README (funcionalidades), guía de docentes y
  `specs/006-bolas-enfadadas/`.

## Fuera de alcance
- Dibujos de enfado nuevos o distintos (cejas en Ojos incluidas): solo si se
  piden.
- Cambios en las mascotas, el mensaje, el sonido o el detector de avisos.
- Enfadarse al pasar el umbral, antes de que salte el aviso: descartado.
- Que el enfado dure al menos lo que dura el mensaje (2 s): descartado.

## Decisiones confirmadas
- El enfado empieza cuando salta el aviso, como las mascotas. — fuente:
  usuario (2026-12-10)
- Acaba cuando el nivel lleva 1 s seguido por debajo del umbral (la regla de
  `PetSadness`). — fuente: usuario (2026-12-10)
- Con el aviso apagado o sin escuchar, siempre tranquilas; si se para el
  micro, vuelven a la calma al momento. — fuente: usuario (2026-12-10)
- Ojos mantiene su párpado oblicuo; el dibujo de ningún tema cambia. —
  fuente: usuario (2026-12-10)
- Cada aviso trae un salto y un temblor, como ahora; entre avisos, solo la
  cara. — fuente: usuario (2026-12-10)
- Al pasar de una mascota a un tema de bolas, las bolas salen tranquilas,
  como las mascotas cuando aparecen. Entre dos temas de bolas, el enfado se
  mantiene. — fuente: usuario (2026-12-10)
- HU-02 (mascotas, mismo fallo de layout) añadida tras la revisión del PR #28; la nueva mascota sale contenta entre mascotas. — fuente: usuario (2026-12-10)
- Una HU, P2, mismas buenas prácticas, Jira `NOISY`. — fuente: usuario
  (2026-12-10)

## Handoff
`architect-agent`, con HU-01.
