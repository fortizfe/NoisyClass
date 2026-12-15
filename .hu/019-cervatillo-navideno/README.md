# Cervatillo navideño — Plan de desarrollo
Jira: Epic [NOISY-78](https://fortizfe.atlassian.net/browse/NOISY-78) en el proyecto `NOISY` (sincronizado el 2026-12-15)

## Objetivo
Una séptima mascota para NoisyClass: un cervatillo kawaii con cuernitos y
motivos navideños, con su propio paisaje navideño, y el mismo estilo, reglas
y cuidado que las otras mascotas.
- Reacciona al ruido igual que las demás: está feliz y hace gracias cuando
  hay calma, se pone triste y llora con el aviso, y se duerme si el micro
  está apagado.
- Se comporta como un cervatillo: trota ligero y hace gracias de cervatillo
  en la nieve.
- Vive en su propio paisaje: un bosque nevado de abetos con un árbol de
  Navidad, regalos y una casita, nieve que cae, de día y de noche, con el
  cielo vivo común.

Fuentes:
- **Usuarios:** docentes en el aula y el grupo de niños que mira la
  pantalla. — fuente: usuario (planes 001–018)
- **Petición:** «un cervatillo con cuernitos con motivos navideños», con un
  fondo también navideño. — fuente: usuario (2026-12-15)
- **Éxito:** el docente elige «Cervatillo» en el grupo «Mascotas» del
  selector y el grupo ve al cervatillo con su gorro de Papá Noel trotando
  por el bosque nevado mientras cae la nieve. Ante el ruido se comporta como
  las otras mascotas. — fuente: usuario (2026-12-15, aprobó el desglose)

## Contexto del proyecto
- Todas las mascotas salen de su lámina desde el plan 011
  (`docs/pet-sheet-v1.md`; validador en `lib/domain/pet_sheet/`; exportador
  en `tool/pet_sheet/`; muñeco 3D en `tool/pet_sheet/rig/`). Una mascota
  nueva se crea con la skill `crear-mascota` (`.claude/skills/`): dibujo en
  `tool/pets/<id>/`, lámina en `assets/pets/<id>/` y test en
  `test/tool/pets/<id>/`.
- Registrar una mascota de lámina (como el Pingüinito, plan 010, HU-03): un
  valor con `isPet: true` en `BallThemeId`
  (`lib/domain/models/ball_theme_id.dart`, se guarda por nombre), una
  entrada `_sheetPet` en `Pets` (`lib/ui/pet/pets.dart`) tras el pingüino,
  sus assets en `pubspec.yaml` y sus textos ES/EN en `lib/l10n/*.arb`
  (`theme<Id>`, `<id>Semantics`).
- Paisaje propio (como la banquisa, plan 010, HU-04): una `LandscapeScenery`
  en `lib/ui/<id>/widgets/<nombre>_scenery.dart` con sus tokens en
  `lib/ui/core/theme/<id>_landscape_colors.dart` (y una paleta de detalles,
  como `ice_floe_palette.dart` o `rooftops_palette.dart`), con tests de
  contraste.
- Hoy ningún paisaje tiene partículas que caigan: la nieve que cae es nueva.

## HUs
| HU | Título | Prioridad | Clientes | Depende de | Jira |
|----|--------|-----------|----------|------------|------|
| [HU-01](HU-01-tema-cervatillo.md) | Tema «Cervatillo» desde su lámina | P2 | todos | — | [NOISY-79](https://fortizfe.atlassian.net/browse/NOISY-79) |
| [HU-02](HU-02-bosque-nevado-navideno.md) | Bosque nevado navideño (día, noche, cielo vivo y nieve que cae) | P2 | todos | HU-01 | [NOISY-80](https://fortizfe.atlassian.net/browse/NOISY-80) |

«Todos» = web, macOS, Windows, Linux, Android e iOS.

## Orden de ejecución
1. HU-01: el cervatillo, que pasea por las montañas del zorro hasta que
   exista su paisaje.
2. HU-02: el bosque nevado navideño.

## Buenas prácticas del plan (aplican a todas las HUs) — fuente: usuario (2026-12-15, «todo igual» que los planes 009 y 010)
- **Tests:** Test-First / TDD con la skill `test-first` (rojo, verde,
  refactor), en las capas unit, widget e integration_test. Los tests comunes
  del registro de mascotas cubren al cervatillo sin escribirlos de nuevo.
- **Arquitectura:** skill `flutter-architecture` (regla de dependencias, una
  clase por fichero). SOLID, KISS y YAGNI: lo común a las mascotas y a los
  paisajes se comparte, no se copia.
- **Calidad:** `dart format`, `flutter analyze` sin avisos
  (very_good_analysis), cobertura ≥ 80 % y CI en verde. Un PR por HU, con
  review de `code-review-ponytail --post` antes de fusionar.
- **Accesibilidad:** WCAG 2.1 AA (contraste, escalado de texto, Semantics,
  objetivos de 44/48 px). Se respeta el movimiento reducido del sistema y de
  la app. Nunca más de 3 destellos por segundo.
- **Privacidad:** sin red y sin escribir en disco más allá de los ajustes
  (lo comprueban los greps de la CI).
- **Rendimiento:** 60 fps en profile (Android de gama media y Chrome).
- **i18n:** textos en ES y EN (gen-l10n).
- **Diseño:** skills `flutter-design`, `apple-design` y `animate`. Tokens
  de la app solo en `lib/ui/core/theme/` (los colores de la lámina, en
  `tool/pets/fawn/`). El usuario aprueba un boceto antes de programar
  (HU-01 y HU-02), y el PR lleva capturas de la app.
- **Licencias:** arte propio dibujado en código, registrado en
  `ASSETS_LICENSES.md`.
- **Documentación:** README (temas) y `specs/` actualizados.

## Fuera de alcance
- Disponibilidad por temporada (solo en Navidad): siempre está en el
  selector; entraría si se pide un calendario de temas.
- Nariz roja brillante: imita a un personaje con marca registrada.
- Sonidos propios (cascabel): el aviso usa los sonidos de HU-04 del plan 001.
- Luces que parpadean: las del árbol y la ventana, fijas.
- Que el cervatillo interactúe con la escena (abrir regalos, tocar el
  árbol); los copos que atrapa o se sacude son parte de su gracia, no del
  paisaje.
- Selector de fondo (el bosque nevado para otra mascota, o al revés).
- Tamaño o «Fondo animado» propios: los valores son compartidos.
- Cambiar el tema por defecto: el Zorrito sigue siéndolo.
- Ciclo de día y noche según la hora real.

## Decisiones confirmadas
- Animal: cervatillo kawaii con cuernitos, pelaje canela con motas blancas
  en el lomo, barriga, hocico y cola crema, mejillas rosas, cuernitos color
  madera clara y contorno marrón oscuro. — fuente: usuario (2026-12-15)
- Motivos navideños del cervatillo: gorro de Papá Noel (rojo con borla
  blanca, con un cascabelito en la punta de la borla) y una ramita de acebo
  en un cuernito. Sin collar ni bufanda. — fuente: usuario (2026-12-15)
- Paseo: trote ligero y elástico, con la misma velocidad media que las
  otras mascotas. — fuente: usuario (2026-12-15)
- Gracias: brinco de cervatillo, sacudirse la nieve, atrapar un copo con la
  lengua (la suave) y mover la cabeza para que suene el cascabelito de la
  borla (sin sonido). — fuente: usuario (2026-12-15)
- Nombre «Cervatillo» / «Little fawn»; `id` `fawn`; tras el Pingüinito en
  `Pets`. — fuente: usuario (2026-12-15)
- Lector de pantalla: «Un cervatillo con gorro de Papá Noel pasea por el
  bosque nevado. El nivel de ruido se lee en el medidor.» / «A little fawn
  in a Santa hat walks through the snowy forest. The noise level is shown on
  the meter.» — fuente: usuario (2026-12-15)
- Siempre disponible en el selector, sin lógica de fechas. — fuente:
  usuario (2026-12-15)
- Paisaje propio: bosque nevado de abetos en capas; un árbol de Navidad
  decorado, regalos y una casita de madera detrás de la franja por la que
  anda, repetidos a lo ancho; nada tapa a la mascota. — fuente: usuario
  (2026-12-15)
- Nieve que cae: pocos copos grandes y lentos, de día y de noche, que
  vuelven a entrar sin saltos; quietos en el cielo con «Fondo animado»
  desactivado o movimiento reducido. — fuente: usuario (2026-12-15)
- Luces del árbol y ventana de la casita: fijas y cálidas de noche, sin
  parpadeo. — fuente: usuario (2026-12-15)
- Dos HUs, una PR por HU; hasta su paisaje, las montañas del zorro. —
  fuente: usuario (2026-12-15)
- P2; tamaño y «Fondo animado» compartidos; el Zorrito sigue por defecto;
  sin sonidos propios; mismas buenas prácticas que los planes 009 y 010. —
  fuente: usuario (2026-12-15, «todo igual»)

## Handoff
`architect`, empezando por HU-01.
