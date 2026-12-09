# HU-02 — Ajustes de estrellas: interruptor e intervalo
Plan: [README](README.md) · Jira: [NOISY-30](https://fortizfe.atlassian.net/browse/NOISY-30) · Prioridad: P2 · Puntos: 2 · Labels: estrellas, ajustes
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
Cinco minutos de calma no valen igual para todos los grupos ni todas las
actividades: con los pequeños un minuto ya es un logro, en un examen media
hora. El docente elige el intervalo, o apaga las estrellas si no las usa.

## Historias
- Como docente quiero elegir cada cuántos minutos de calma se gana una
  estrella, para adaptar el reto a mi grupo y a la actividad.
- Como docente quiero ocultar el contador de estrellas, para que la pantalla
  no tenga nada que no uso.

## Criterios de aceptación

### Sección «Estrellas» en Ajustes
- **Dado** el panel de Ajustes, **cuando** lo abro, **entonces** hay una
  sección «Estrellas» / «Stars» con el interruptor «Estrellas» (encendido por
  defecto) y, con él encendido, el deslizador «Una estrella cada» con valor
  «5 min».
- **Dado** el deslizador, **cuando** lo muevo, **entonces** va de 1 a 30
  minutos en pasos de 1 y muestra el valor («1 min», «12 min»); el lector de
  pantalla lo anuncia en palabras con plural («1 minuto», «12 minutos» /
  «1 minute», «12 minutes»).
- **Dado** el interruptor apagado, **cuando** miro la sección, **entonces**
  el deslizador se oculta con el mismo fundido que los tiempos del aviso
  (sin animación con movimiento reducido).

### Efecto en el contador
- **Dado** un intervalo de N minutos, **cuando** pasan N minutos en calma
  escuchando, **entonces** se gana una estrella (las reglas de HU-01 no
  cambian, solo la duración).
- **Dado** un intervalo a medias, **cuando** cambio el valor del deslizador
  y lo suelto, **entonces** el progreso vuelve a 0 y las estrellas ganadas
  no cambian; mientras arrastro, no se reinicia en cada paso.
- **Dado** el interruptor apagado, **cuando** veo la pantalla principal,
  **entonces** el contador de estrellas desaparece (compacto y expandido) y
  no corre el tiempo.
- **Dado** que vuelvo a encender el interruptor, **cuando** veo la pantalla
  principal, **entonces** el contador reaparece con las estrellas que tenía
  en esta sesión y el progreso a 0.

### Guardado
- **Dado** un intervalo y un estado del interruptor elegidos, **cuando**
  cierro y abro la app, **entonces** se conservan (las estrellas no: empiezan
  en 0).
- **Dado** un valor guardado inválido (fuera de 1–30, de otro tipo o ausente),
  **cuando** arranca la app, **entonces** se usa el valor por defecto de ese
  campo sin afectar a los demás ajustes.
- **Dado** «Restablecer ajustes», **cuando** lo confirmo, **entonces** las
  estrellas vuelven a encendidas y 5 minutos.

### Accesibilidad y layouts
- **Dado** teclado o lector de pantalla, **cuando** recorro la sección,
  **entonces** interruptor y deslizador son accesibles, con objetivos
  ≥ 44/48 y etiquetas en ES y EN.
- **Dado** la hoja de Ajustes (compacto) o el panel lateral (expandido),
  **cuando** veo la sección, **entonces** sigue el mismo diseño que el resto
  de secciones y se lee al 200 % de texto.

## Dependencias
Bloqueada por: HU-01 (el contador que se configura) · Bloquea a: —

## Decisiones confirmadas
- Deslizador de 1 a 30 minutos, pasos de 1, por defecto 5, guardado. —
  fuente: usuario (2026-12-09)
- Interruptor «Estrellas» encendido por defecto; apagado oculta el contador.
  — fuente: usuario (2026-12-09)
- Cambiar el intervalo reinicia el progreso, no las estrellas. — fuente:
  usuario (2026-12-09)
- Ajustes guardados como el resto (`AppSettings`, claves `nc.*`, lectura
  tolerante). — fuente: `lib/domain/models/app_settings.dart`, confirmado por
  el usuario (2026-12-09)

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`). Unit de `AppSettings` (defaults, rangos,
  lectura tolerante, `toMap`/`fromMap`); unit del ViewModel (cambio de
  intervalo reinicia el progreso solo al soltar, apagar/encender); widget de
  la sección y de la pantalla con el contador oculto; integration_test que
  cambia el intervalo y gana una estrella con reloj falso.
- Diseño: `flutter-architecture`, SOLID, KISS, YAGNI, una clase por fichero;
  reutilizar `SettingsSection`, `SettingsSwitchRow` y `SettingsSliderRow`.
- Accesibilidad: WCAG 2.1 AA, 44/48, valores del deslizador en palabras.
- Seguridad y privacidad: solo se guardan los dos ajustes; nada de estrellas.
- Errores y observabilidad: valores guardados inválidos se corrigen al leer.
- Documentación: README, guía de docentes (tabla de ajustes), `specs/`.

## Definition of Done
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Buenas prácticas exigidas cumplidas y revisadas
- [ ] Quality gates en verde (format, analyze, cobertura ≥ 80 %, CI × 6)
- [ ] Documentación actualizada
- [ ] Capturas de la sección en compacto y expandido en el PR

## Fuera de alcance
- Intervalos por debajo de 1 minuto o con segundos: si se pide.
- Guardar las estrellas: ver README del plan.

## Handoff
`architect-agent`: dónde va la sección «Estrellas» en el orden del panel de
Ajustes y los nombres de las claves `nc.*`.
