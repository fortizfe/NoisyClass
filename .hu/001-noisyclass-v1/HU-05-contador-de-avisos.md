# HU-05 — Ver y reiniciar el contador de avisos
Plan: [README](README.md) · Jira: [NOISY-6](https://fortizfe.atlassian.net/browse/NOISY-6) · Prioridad: P2 · Puntos: 2 · Labels: alerta
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
Un contador visible convierte el aviso en un pequeño reto para el grupo
("hoy solo 2 avisos") sin guardar ningún historial.

## Historias
- Como docente quiero ver cuántas veces se ha superado el umbral en la sesión y
  poder ponerlo a cero, para usarlo como reto con el grupo.

## Criterios de aceptación
- **Dado** la pantalla principal, **cuando** la veo, **entonces** hay un contador de
  avisos que empieza en 0 al abrir la app.
- **Dado** que salta un aviso de HU-03, **cuando** se muestra, **entonces** el
  contador sube en 1 (solo los avisos que realmente saltan, sin contar los
  bloqueados por la pausa).
- **Dado** el botón "Reiniciar", **cuando** lo pulso, **entonces** el contador vuelve a
  0. **Cuando** lo pulso por accidente, antes se muestra un diálogo de confirmación
  "¿Reiniciar contador?" (Cancelar / Reiniciar), accesible con teclado y lector de pantalla.
- **Dado** que cierro y vuelvo a abrir la app, **cuando** arranca, **entonces** el
  contador está en 0: no se guarda entre sesiones.
- **Dado** un lector de pantalla, **cuando** enfoco el contador, **entonces** se
  anuncia "Avisos en esta sesión: N". Al subir, el anuncio no duplica el del
  aviso de HU-03.
- **Dado** una pantalla compacta o expandida, **cuando** veo la pantalla principal,
  **entonces** el contador se lee bien, no tapa la animación y el botón mide
  ≥ 44/48.

## Dependencias
Bloqueada por: HU-03 · Bloquea a: —

## Decisiones confirmadas
- El contador es solo de la sesión, se reinicia a mano y no hay historial. — fuente: usuario (2026-11-29)
- El reinicio se confirma antes con un diálogo. — fuente: usuario (2026-11-29)

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`): unit del contador conectado al detector de HU-03 y widget del botón y las semantics.
- Diseño: `flutter-architecture`, SOLID, KISS, YAGNI y una clase por fichero.
- Accesibilidad: WCAG 2.1 AA, objetivos de 44/48 y anuncios sin duplicar.
- i18n: ES y EN.

## Definition of Done
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Buenas prácticas cumplidas y revisadas en el PR; CI en verde

## Fuera de alcance
- Historial y estadísticas entre sesiones: en un plan posterior, si se pide.

## Handoff
`architect-agent` debe decidir:
- Dónde se coloca el contador.
- El reinicio ya está decidido: se confirma con un diálogo.
