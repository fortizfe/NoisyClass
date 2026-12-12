# HU-01 — Formato «NoisyClass Pet Sheet v1»: especificación, validador y exportador
Plan: [README](README.md) · Jira: [NOISY-50](https://fortizfe.atlassian.net/browse/NOISY-50) · Prioridad: P2 · Puntos: 5 · Labels: temas, animación, láminas
Clientes: herramientas de desarrollo (tests y `tool/`); no cambia la app

## Contexto y valor
Hoy cada mascota necesita su propia lógica y su dibujo en la app. Un formato
de lámina con los estados de NoisyClass permite describir una mascota como
datos (una imagen y un manifiesto) que un motor común puede reproducir
(HU-03). Esta HU fija el formato y da las herramientas para producir y
comprobar láminas, probándolas con una mascota que ya existe: el Gatito.

## Historias
- Como creador de mascotas quiero una especificación clara del formato, para
  saber exactamente qué filas, fotogramas y reglas debe cumplir una lámina.
- Como creador de mascotas quiero un validador, para saber al momento si una
  lámina es correcta y qué falla.
- Como creador de mascotas quiero exportar a lámina una mascota dibujada en
  código, para no montar la imagen a mano.

## Criterios de aceptación

### Especificación
- **Dado** el repositorio, **cuando** busco el formato, **entonces** hay una
  especificación versionada («NoisyClass Pet Sheet v1») que describe:
  - los ficheros: `pet.json` y la lámina (PNG o WebP, fondo transparente);
  - el manifiesto: `id`, nombre en ES y EN, texto para lector de pantalla en
    ES y EN, tamaño de celda (384 × 416 por defecto), línea de suelo, los
    estados con sus filas, y autor y licencia;
  - los estados obligatorios: `walk`, `idle`, `sad-enter`, `sad`,
    `sleep-enter`, `sleep`, y de 2 a 4 gracias (`trick-*`), exactamente una
    marcada como suave; y los opcionales: `walk-left` y `sad-exit`;
  - para cada fila: número de fotogramas, duración de cada uno en ms y modo
    (`loop` o `once`);
  - las reglas de dibujo: misma escala en todos los fotogramas, pies sobre la
    línea de suelo, mirando a la derecha, sin efectos separados del cuerpo,
    sin sombras, texto ni fondo, y como mucho 3 destellos por segundo;
  - qué hace la app con cada estado: `walk` reflejada si no hay `walk-left`;
    `sad-exit` = `sad-enter` al revés si falta; primer fotograma de `idle`
    como imagen fija del movimiento reducido; «z» y temblor del aviso
    dibujados por la app.
- **Dado** la especificación, **cuando** la comparo con Codex, **entonces**
  explica en qué se parece y en qué se diferencia (estados, celda,
  transiciones), con la fuente del formato de Codex.

### Validador
- **Dado** una lámina y su manifiesto, **cuando** los valido, **entonces** se
  comprueba que:
  - el manifiesto tiene todos los campos obligatorios y valores con sentido
    (tamaños positivos, duraciones > 0, de 2 a 4 gracias, una sola suave);
  - la imagen mide exactamente columnas × celda por filas × celda, y cada
    estado obligatorio tiene su fila;
  - cada fila tiene, como mínimo, un píxel visible en cada fotograma
    declarado, y las celdas sobrantes son totalmente transparentes (sin color
    escondido en los píxeles transparentes);
  - en cada fotograma, nada pasa por debajo de la línea de suelo y lo más
    bajo de la figura queda sobre ella (con la tolerancia que fije la
    especificación);
  - ningún fotograma toca el borde de su celda (margen de seguridad de la
    especificación).
- **Dado** una lámina con errores, **cuando** la valido, **entonces** el
  informe dice cada error con su estado, fila y fotograma, y la lámina no se
  da por válida.
- **Dado** una lámina válida, **cuando** la valido, **entonces** el resultado
  es «válida» sin avisos.
- **Dado** los tests, **cuando** corren, **entonces** hay láminas de prueba
  incorrectas (tamaño, celda sobrante con color, fotograma vacío, figura bajo
  el suelo, manifiesto incompleto) y cada una falla por su motivo.

### Exportador
- **Dado** una mascota dibujada en código que da su postura para cada estado
  y fotograma, **cuando** la exporto, **entonces** se genera la lámina y su
  manifiesto según la especificación, y el resultado pasa el validador.
- **Dado** el exportador, **cuando** genero la lámina, **entonces** también
  genera una hoja de contacto (todos los fotogramas por fila, con el nombre
  del estado) para revisarla a simple vista.
- **Dado** el exportador, **cuando** lo ejecuto, **entonces** funciona desde
  una herramienta del repositorio (como `tool/generate_app_icon.dart`), sin
  red y sin formar parte de la app.

### Lámina de referencia: el Gatito
- **Dado** el Gatito (plan 009), **cuando** los tests generan su lámina con
  el exportador, **entonces** pasa el validador, con todos los estados: su
  paseo, reposo, entrar en tristeza y llorar, acurrucarse y dormir, y sus
  cuatro gracias (lavarse la cara, la suave).
- **Dado** la lámina del Gatito, **cuando** corren los tests, **entonces** se
  genera en ellos y no se incluye en la app ni se guarda en el repositorio.
- **Dado** el Gatito y las otras mascotas, **cuando** se añade el exportador,
  **entonces** la app no cambia: se dibujan igual y sus tests siguen en verde.

## Dependencias
Bloqueada por: nada. · Bloquea a: HU-02.

## Decisiones confirmadas
- Formato propio inspirado en Codex: `pet.json` + lámina; celda declarada en
  el manifiesto, 384 × 416 por defecto; PNG y WebP. — fuente: usuario
  (2026-12-12)
- Estados obligatorios y opcionales, y lo que dibuja la app («z», temblor,
  reflejo de `walk`, `sad-enter` al revés), como en el README del plan. —
  fuente: usuario (2026-12-12)
- La lámina del Gatito se genera en los tests; no va en la app. — fuente:
  usuario (2026-12-12)
- El exportador es una herramienta del repositorio, fuera de la app. —
  fuente: usuario (2026-12-12, la skill exporta desde código fuera de `lib/`)

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`). El validador y el exportador se prueban
  con láminas correctas e incorrectas; la lámina del Gatito, en un test.
- Diseño: `flutter-architecture`. Las reglas del formato (manifiesto, filas,
  validación) en Dart puro, sin depender de la UI. SOLID, KISS y YAGNI: solo
  los campos y reglas que piden los estados confirmados.
- Accesibilidad: el formato exige los textos de lector de pantalla en ES y EN
  y el límite de 3 destellos por segundo.
- Seguridad y privacidad: sin red; el validador no confía en el manifiesto
  (tamaños y números absurdos se rechazan, no rompen la herramienta).
- Errores: mensajes claros por estado, fila y fotograma.
- Documentación: la especificación, y README (sección sobre el formato).

## Definition of Done
- [ ] Especificación «NoisyClass Pet Sheet v1» en el repositorio
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] La lámina del Gatito pasa el validador; su hoja de contacto en el PR
- [ ] La app no cambia: los tests de las cinco mascotas siguen en verde
- [ ] Revisión de `reviewer-agent`; CI en verde

## Fuera de alcance
- El motor de láminas en la app (HU-03) y la skill (HU-02).
- Exportar al formato de Codex; importar láminas del usuario.
- Pasar a lámina las otras mascotas dibujadas en código.

## Handoff
`architect-agent` debe decidir:
- Dónde viven la especificación, el modelo del manifiesto y el validador
  (lo que también usará la app en HU-03, en `lib/domain/`).
- Cómo codifica el exportador PNG y WebP desde Flutter/Dart, y cómo expone
  cada mascota sus posturas por estado y fotograma.
- La tolerancia de la línea de suelo y el margen de seguridad.
