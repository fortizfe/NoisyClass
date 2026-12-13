# HU-02 — Elegir la duración de la cuenta atrás
Plan: [README](README.md) · Jira: [NOISY-64](https://fortizfe.atlassian.net/browse/NOISY-64) · Prioridad: P2 · Puntos: 2
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
Cada actividad dura lo suyo: dos minutos para recoger, veinte para una
ficha, una hora para un examen. El docente pone los minutos y segundos que
quiera, de 1:00 a 99:59, y la app los recuerda para la próxima vez.

## Historias
- Como docente quiero poner los minutos y segundos de la cuenta atrás, para
  ajustarla a la actividad.
- Como docente quiero que la app recuerde la última duración, para no
  volver a ponerla cada clase.

## Criterios de aceptación

### Selector
- **Dado** la cuenta atrás parada, en pausa o agotada, **cuando** toco el
  tiempo, **entonces** el control (HU-01) muestra, además de los botones, un
  selector de minutos y otro de segundos con botones − y + y el valor
  actual («10» : «00»).
- **Dado** el selector de minutos, **cuando** pulso − o +, **entonces** va
  de 1 a 99 de uno en uno, sin pasar de los límites (el botón del límite se
  desactiva).
- **Dado** el selector de segundos, **cuando** pulso − o +, **entonces** va
  de 00 a 59 de uno en uno, sin pasar de los límites.
- **Dado** 99:59, **cuando** miro el selector, **entonces** es el máximo
  posible; **dado** 1:00, es el mínimo (no se puede bajar de 1 minuto con
  0 segundos ni dejar los minutos a 0).
- **Dado** la cuenta atrás en marcha, **cuando** toco el tiempo, **entonces**
  el selector no se puede tocar (se ve desactivado y el lector lo dice);
  solo se ofrecen Pausar y Reiniciar.

### Aplicar
- **Dado** una duración nueva en el selector, **cuando** la aplico,
  **entonces** la cuenta atrás se reinicia con esa duración, parada: los 10
  tramos en verde y el tiempo nuevo a la derecha. No hace falta confirmar:
  el cambio es del propio docente y solo se puede hacer parada o en pausa.
- **Dado** la cuenta atrás agotada, **cuando** aplico una duración (nueva o
  la misma), **entonces** vuelve a estar parada y lista para Empezar.
- **Dado** el control abierto, **cuando** lo cierro sin aplicar, **entonces**
  la duración y el estado no cambian.
- **Dado** un cambio sin aplicar en el selector, **cuando** miro el control,
  **entonces** Empezar (o Seguir) está desactivado, y se vuelve a activar al
  aplicar o al dejar el selector como estaba.
- **Dado** una duración nueva aplicada, **cuando** miro el control,
  **entonces** sigue abierto, el foco está en Empezar y el lector anuncia la
  duración nueva («Duración: 1 minuto 30 segundos»).
- **Dado** una duración larga (p. ej. 99:59), **cuando** corre, **entonces**
  la cinta sigue teniendo 10 tramos y los colores siguen los mismos
  porcentajes (HU-01).

### Guardado
- **Dado** una duración aplicada, **cuando** cierro y abro la app, **entonces**
  la cuenta atrás aparece parada con esa duración.
- **Dado** la primera vez (nada guardado), **cuando** activo la cuenta
  atrás, **entonces** la duración es 10:00.
- **Dado** un valor guardado inválido (fuera de 1:00–99:59, de otro tipo o
  ausente), **cuando** arranca la app, **entonces** se usa 10:00 sin afectar
  a los demás ajustes.
- **Dado** «Restablecer ajustes», **cuando** lo confirmo, **entonces** la
  duración vuelve a 10:00 (y la cuenta atrás se apaga, HU-01).

### Accesibilidad y layouts
- **Dado** el lector de pantalla, **cuando** llego a un selector, **entonces**
  lee solo su valor con la unidad y su plural («12 minutos» / «1 minuto»,
  «30 segundos» / «1 segundo»; «12 minutes» / «1 minute»), y los botones
  − y + tienen etiqueta («Menos minutos» /
  «Fewer minutes»…). Al cambiar, se anuncia el nuevo valor.
- **Dado** el teclado, **cuando** recorro el control, **entonces** llego a
  los selectores con Tab y las flechas arriba/abajo suben y bajan el valor.
- **Dado** el layout compacto, **cuando** abro el control, **entonces** los
  botones − y + miden al menos 44/48 px y todo cabe sin desplazarse en un
  móvil de 360 px de ancho.
- **Dado** el layout expandido, **cuando** abro el control, **entonces** se
  ve junto al tiempo de la cinta, sin tapar la barra del ruido.
- **Dado** texto al 200 %, **cuando** abro el control, **entonces** nada se
  corta ni se solapa (puede desplazarse por dentro).

## Dependencias
Bloqueada por: HU-01 (la cuenta atrás y su control) · Bloquea a: —

## Decisiones confirmadas
- De 1:00 a 99:59, segundos de 00 a 59. — fuente: usuario (2026-12-13)
- Por defecto 10:00; la duración se guarda. — fuente: usuario (2026-12-13)
- Se elige en el control que se abre al tocar el tiempo, con − y + para
  minutos y segundos (lienzo, propuesta C). — fuente: usuario (2026-12-13,
  aprobó el diseño)
- La duración solo se cambia parada o en pausa; aplicar una nueva la
  reinicia. — fuente: usuario (2026-12-13)
- Tras agotarse, se vuelve a poner un tiempo con Reiniciar o aplicando una
  duración. — fuente: usuario (2026-12-13)
- «Restablecer ajustes» vuelve a 10:00. — fuente: usuario (2026-12-13)
- Se aplica con un botón «Aplicar»; con un cambio sin aplicar, Empezar /
  Seguir se desactivan hasta aplicarlo o deshacerlo. — fuente: usuario
  (2026-12-13)
- «Aplicar» no cierra el control: el foco pasa a Empezar y el lector anuncia
  la duración nueva. — fuente: usuario (2026-12-13)
- El lector dice de cada selector solo el número con su unidad y plural
  («12 minutos» / «1 minuto»). — fuente: usuario (2026-12-13)
- Las cifras de los selectores van en 24 px (no los 34 del lienzo) para que
  quepan en el popover de 320 con dianas de 48. — fuente: usuario
  (2026-12-13)

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`). Unit de la regla de la duración en
  `lib/domain/` (límites, aplicar
  reinicia, solo parada/en pausa/agotada); unit de `AppSettings` (por
  defecto, lectura tolerante, `toMap`/`fromMap`); widget del control (−/+,
  límites desactivados, en marcha desactivado, teclado, texto al
  200 %); integration_test que pone 1:30, la empieza y la ve agotarse con
  reloj falso, y la recuerda tras reiniciar la app.
- Diseño: `flutter-architecture`, SOLID, KISS, YAGNI, una clase por fichero;
  `flutter-design`. Un único widget de selector reutilizado para minutos y
  segundos.
- Accesibilidad: WCAG 2.1 AA, como en los criterios.
- Seguridad y privacidad: solo se guarda la duración, siempre dentro del
  rango.
- Errores y observabilidad: valores guardados inválidos se corrigen al leer.
- Documentación: README, guía de docentes (cómo poner la duración) y
  `specs/`.

## Definition of Done
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Buenas prácticas exigidas cumplidas y revisadas
- [ ] Quality gates en verde (format, analyze, cobertura ≥ 80 %, CI × 6)
- [ ] Documentación actualizada
- [ ] Capturas del control en compacto y expandido, claro y oscuro, en el PR

## Fuera de alcance
- Escribir los minutos y segundos con el teclado en un campo de texto: si
  se pide (hoy, − y + y las flechas).
- Duraciones predefinidas (botones «5 min», «10 min»…) o una lista de
  favoritas: si se pide.
- Cambiar la duración con la cuenta atrás en marcha: descartado.
- Lo demás: ver «Fuera de alcance» del README del plan.

## Handoff
`architect-agent`: cómo se aplica la duración (botón «Aplicar» o al cerrar
el control), la clave `nc.*` y cómo se guarda (segundos totales o minutos y
segundos).
