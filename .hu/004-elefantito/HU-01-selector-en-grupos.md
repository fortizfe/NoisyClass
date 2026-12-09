# HU-01 — Selector de temas en dos grupos: «Mascotas» y «Bolas»
Plan: [README](README.md) · Jira: [NOISY-25](https://fortizfe.atlassian.net/browse/NOISY-25) · Prioridad: P2 · Puntos: 2 · Labels: temas, ajustes
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
Hoy el selector de temas es una sola rejilla: las cinco de bolas y, al final,
las mascotas. Con una tercera mascota, y más en el futuro, las mascotas
quedarían al fondo y mezcladas con las bolas. Separarlas en dos grupos con
título, mascotas primero, ayuda al docente a encontrar el personaje que busca
y deja sitio a N mascotas.

## Historias
- Como docente quiero ver los temas agrupados en «Mascotas» y «Bolas», con
  las mascotas primero, para encontrar rápido el tipo de tema que busco.

## Criterios de aceptación

### Grupos
- **Dado** la sección de temas de ajustes, **cuando** la abro, **entonces**
  veo primero el título «Mascotas» (ES) / «Pets» (EN) con las tarjetas de las
  mascotas, y después el título «Bolas» (ES) / «Balls» (EN) con las de bolas.
- **Dado** el grupo «Mascotas», **cuando** lo veo, **entonces** las mascotas
  están en orden de llegada (Zorrito, Conejito y las que vengan), dos por
  fila como hoy.
- **Dado** el grupo «Bolas», **cuando** lo veo, **entonces** están los temas
  de bolas en su orden de hoy, dos por fila.
- **Dado** cualquier tema elegido, **cuando** abro el selector, **entonces**
  la marca de seleccionado, el guardado y las filas de ajustes que se
  muestran (de bolas o de mascota) funcionan igual que hoy.

### Accesibilidad
- **Dado** un lector de pantalla, **cuando** recorre la sección, **entonces**
  anuncia «Mascotas» y «Bolas» como encabezados, y cada tarjeta con su nombre
  y si está seleccionada.
- **Dado** el teclado, **cuando** recorro los ajustes con Tab, **entonces** el
  orden sigue el orden visual (las mascotas antes que las bolas) y los títulos
  no son paradas de tabulación.
- **Dado** el texto al 200 %, **cuando** veo los grupos, **entonces** los
  títulos y los nombres caben sin cortarse ni solaparse.
- **Dado** el modo claro y el oscuro, **cuando** veo los títulos, **entonces**
  cumplen 4,5:1 sobre el fondo del panel.

### Layouts
- **Dado** el layout compacto (hoja de ajustes) y el expandido (panel
  lateral), **cuando** veo los grupos, **entonces** se ven completos y con los
  objetivos táctiles de 44/48 px de hoy.

## Dependencias
Bloqueada por: nada. · Bloquea a: HU-02 (el elefante aparece en el grupo «Mascotas»).

## Decisiones confirmadas
- Dos grupos con título, «Mascotas» primero y «Bolas» después; las mascotas
  en orden de llegada. — fuente: usuario (2026-12-09)
- Títulos «Mascotas» / «Pets» y «Bolas» / «Balls». — fuente: usuario
  (2026-12-09, aceptó el desglose)
- Se entrega sola, con el zorro y el conejo. — fuente: usuario (2026-12-09,
  aceptó el desglose)

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`). Widget tests del orden de los grupos y
  las tarjetas, encabezados en Semantics, orden de Tab, ES/EN, 200 %, guías
  de accesibilidad en compacto y expandido, claro y oscuro.
- Diseño: `flutter-architecture` y `flutter-design`; los títulos usan los
  estilos y tokens existentes de los títulos de sección
  (`lib/ui/core/theme/`).
- Accesibilidad: WCAG 2.1 AA.
- Seguridad: sin cambios (no hay datos nuevos).
- Documentación: README (temas).

## Definition of Done
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Buenas prácticas exigidas cumplidas y revisadas
- [ ] Quality gates del proyecto en verde (lint, tests, CI)
- [ ] Documentación actualizada; textos ES/EN
- [ ] Capturas del selector (compacto y expandido, claro y oscuro) en el PR
- [ ] Revisión de `reviewer-agent`

## Fuera de alcance
- Plegar o filtrar los grupos: si el número de temas crece mucho.
- Cambiar el aspecto de las tarjetas o sus miniaturas.

## Handoff
`architect-agent` debe decidir cómo obtiene el selector la lista de mascotas
para no tener que tocarlo con cada mascota nueva (lo completa el registro de
HU-02).
