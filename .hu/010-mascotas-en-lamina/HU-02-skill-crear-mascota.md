# HU-02 — Skill «crear mascota» (dibujada en código y exportada)
Plan: [README](README.md) · Jira: [NOISY-51](https://fortizfe.atlassian.net/browse/NOISY-51) · Prioridad: P2 · Puntos: 3 · Labels: temas, láminas, skill
Clientes: repositorio (Claude Code, `.claude/skills/`); no cambia la app

## Contexto y valor
Con el formato y el exportador de HU-01, crear una mascota sigue siendo un
proceso largo con muchas reglas: boceto, posturas, contraste, validación,
licencias. Una skill del repositorio guarda ese proceso y lo repite igual
cada vez, para que cualquiera que trabaje en NoisyClass pueda crear una
mascota con la misma calidad que las actuales.

## Historias
- Como creador de mascotas quiero una skill que me guíe paso a paso, para
  crear una mascota en lámina sin olvidar ninguna regla del proyecto.
- Como revisor quiero que la skill deje todo listo para un PR, para revisar
  la mascota con su boceto aprobado, su hoja de contacto y su licencia.

## Criterios de aceptación

### Ubicación y activación
- **Dado** el repositorio, **cuando** lo abro con Claude Code, **entonces**
  la skill está en `.claude/skills/` y se ofrece al pedir crear una mascota
  nueva (por ejemplo «crea una mascota pingüino»).
- **Dado** la skill, **cuando** la leo, **entonces** remite a la
  especificación de HU-01 en lugar de copiarla, para que no se desfasen.

### Flujo
- **Dado** una petición de mascota, **cuando** se usa la skill, **entonces**
  sigue estos pasos, en orden:
  1. Recoge lo que define la mascota y pregunta lo que falte: animal,
     colores, paseo, gracias (de 2 a 4) y cuál es la suave, nombre en ES y
     EN.
  2. Prepara un boceto (cada estado de la lámina, de día y de noche, en el
     paisaje en el que vaya a andar) y espera la aprobación del usuario
     antes de dibujar en código.
  3. Escribe el código de dibujo de la mascota fuera de `lib/`, con una
     postura por estado y fotograma, y sus colores con el contraste
     comprobado (silueta ≥ 3:1 sobre su paisaje de día, de noche y al
     dormir).
  4. Exporta la lámina y el manifiesto con el exportador de HU-01 y los pasa
     por el validador; si fallan, corrige y repite.
  5. Genera la hoja de contacto y la revisa a simple vista: misma mascota en
     todas las filas, pies en el suelo, paseo que se lee hacia la derecha,
     gracias distintas entre sí, nada recortado.
  6. Añade la entrada de la mascota en `ASSETS_LICENSES.md` (origen,
     licencia y fecha).
  7. Termina con un resumen: ficheros creados, resultado del validador y
     enlace a la hoja de contacto, listo para un PR.
- **Dado** la skill, **cuando** termina, **entonces** no registra la mascota
  en la app (eso lo hace la HU de su tema), y lo dice en su resumen.

### Reglas que aplica
- **Dado** la skill, **cuando** guía la creación, **entonces** exige las
  reglas del proyecto: estilo kawaii como las otras mascotas, sin red, arte
  propio dibujado en código, como mucho 3 destellos por segundo, textos en
  ES y EN, y boceto aprobado antes de dibujar.
- **Dado** una petición fuera de su alcance (generar con IA, dibujar a mano,
  importar una lámina ajena, copiar una mascota de otro producto), **cuando**
  llega, **entonces** la skill lo dice y no lo hace.

### Prueba de la skill
- **Dado** la skill terminada, **cuando** se revisa en el PR, **entonces** se
  comprueba con un recorrido de prueba que llega hasta el boceto (sin crear
  todavía una mascota real: el pingüino se crea en HU-03).

## Dependencias
Bloqueada por: HU-01 (formato, validador y exportador). · Bloquea a: HU-03.

## Decisiones confirmadas
- La skill vive en el repositorio (`.claude/skills/`). — fuente: usuario
  (2026-12-12)
- Cubre solo el camino «dibujada en código y exportada». — fuente: usuario
  (2026-12-12)
- Entrega todo listo para PR: boceto aprobado, código de dibujo fuera de
  `lib/`, lámina y manifiesto validados, entrada en `ASSETS_LICENSES.md` y
  hoja de contacto. Registrarla en la app queda fuera. — fuente: usuario
  (2026-12-12)
- El boceto se aprueba antes de dibujar, como en los planes 008 y 009. —
  fuente: usuario (2026-12-12, «todo igual»)

## Buenas prácticas exigidas
- Tests: la skill no es código de la app; se prueba con el recorrido de
  prueba del PR. Las herramientas que use ya están probadas en HU-01.
- Diseño: KISS. La skill se apoya en el exportador y el validador y en las
  skills de diseño del proyecto (`flutter-design`, `apple-design`,
  `animate`), sin repetirlas.
- Accesibilidad: exige el contraste de la silueta, los textos de lector de
  pantalla y el límite de destellos.
- Seguridad y privacidad: sin red; nada de arte ajeno.
- Documentación: la propia skill, y README (cómo crear una mascota).

## Definition of Done
- [ ] Skill en `.claude/skills/`, que remite a la especificación de HU-01
- [ ] Recorrido de prueba hasta el boceto descrito en el PR
- [ ] README con cómo crear una mascota
- [ ] Revisión de `reviewer-agent`; CI en verde

## Fuera de alcance
- Crear el pingüino (HU-03).
- Generación con IA, dibujo a mano e importación de láminas ajenas.
- Registrar la mascota en la app desde la skill.

## Handoff
`architect-agent` debe decidir:
- La estructura de la skill (SKILL.md y referencias) y dónde guarda la
  mascota sus ficheros (código de dibujo, lámina, manifiesto, hoja de
  contacto).
- Cómo prepara el boceto (el lienzo de bocetos del proyecto u otra vía).
