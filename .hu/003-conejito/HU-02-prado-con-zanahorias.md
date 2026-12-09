# HU-02 — Prado con zanahorias (día, noche y cielo vivo)
Plan: [README](README.md) · Jira: [NOISY-23](https://fortizfe.atlassian.net/browse/NOISY-23) · Prioridad: P2 · Puntos: 3 · Labels: temas, animación
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
Con HU-01 el conejito salta por las montañas del zorro. Un paisaje propio
—un prado verde con flores, zanahorias y una madriguera— le da su mundo y lo
distingue del zorro a primera vista. Mantiene todo lo que funcionó con el
zorro: día y noche, nubes, sol con cara y noche al dormir.

## Historias
- Como alumno quiero ver al conejito en su prado con zanahorias, para sentir
  que es un personaje distinto con su propio mundo.
- Como docente quiero que el prado se adapte al modo claro u oscuro y respete
  el contraste, para usarlo en cualquier aula.

## Criterios de aceptación

### Boceto previo
- **Dado** esta HU, **cuando** empieza, **entonces** se presenta un boceto del
  prado (día y noche, con el conejito encima, compacto y expandido) y el
  usuario lo aprueba antes de programar.

### Escena
- **Dado** el tema Conejito, **cuando** está activo, **entonces** el fondo es
  un prado: colinas verdes suaves (sin montañas nevadas), flores, zanahorias
  asomando y una madriguera, con sol y nubes en el cielo. El tema Zorrito
  sigue con sus montañas.
- **Dado** el modo claro, **cuando** veo el prado, **entonces** es de día;
  **y** en modo oscuro es de noche (luna con cara, estrellas, tonos apagados).
  Al cambiar de modo, el fundido es suave como en las montañas.
- **Dado** cualquier tamaño de ventana (compacto, expandido, muy ancho),
  **cuando** veo el prado, **entonces** se escala y se repite como las
  montañas: sin cortes en el cielo, sin costuras entre repeticiones y sin
  dejar huecos sin dibujar.
- **Dado** el conejito sobre el prado, **cuando** lo veo, **entonces** apoya en
  el suelo de la escena y se distingue del fondo (≥ 3:1 en su silueta).
- **Dado** el selector de temas, **cuando** veo la vista previa de Conejito,
  **entonces** muestra al conejo sobre su prado, de día o de noche según el modo.

### Cielo vivo (igual que el zorro)
- **Dado** "Fondo animado" activado y sin movimiento reducido, **cuando** pasa
  el tiempo, **entonces** las nubes se desplazan despacio y vuelven a entrar
  sin saltos.
- **Dado** el ánimo del conejito, **cuando** cambia, **entonces** el sol o la
  luna cambian de cara como con el zorro (sonríe, triste con el aviso, ojos
  cerrados al dormir), con transición suave.
- **Dado** el modo claro y el conejito dormido, **cuando** se duerme,
  **entonces** el prado pasa gradualmente a la noche (con el mismo tope que el
  zorro para no bajar el contraste) y vuelve al día al despertar.
- **Dado** "Fondo animado" desactivado o movimiento reducido, **cuando** veo el
  prado, **entonces** está quieto, con cara sonriente y de día en modo claro.

### Contraste y accesibilidad
- **Dado** el medidor, el aviso de micro perdido, los controles y el panel de
  ajustes sobre el prado, **cuando** los veo en claro, oscuro y durante la
  noche por sueño, **entonces** cumplen AA (4,5:1 texto, 3:1 elementos).
- **Dado** un lector de pantalla, **cuando** cambia el cielo, **entonces** no
  se anuncia nada (decorativo).
- **Dado** cualquier animación del prado, **cuando** se mueve, **entonces**
  nunca hay más de 3 destellos por segundo.

### Rendimiento
- **Dado** el prado animado con el conejito, **cuando** mido en profile,
  **entonces** se mantienen 60 fps en un Android de gama media y en Chrome; el
  prado se repinta solo cuando cambia (capas separadas como las montañas).

## Dependencias
Bloqueada por: HU-01 (el tema Conejito). · Bloquea a: nada.

## Decisiones confirmadas
- Paisaje propio para el conejito: prado con zanahorias (colinas verdes,
  flores, zanahorias, madriguera). — fuente: usuario (2026-12-09)
- Día y noche según el modo, con el mismo cielo vivo del zorro (nubes, sol con
  cara, noche al dormir, "Fondo animado", movimiento reducido). — fuente:
  usuario (2026-12-09, "mismas decisiones que el zorrito")
- El zorro conserva sus montañas; no hay selector de fondo. — fuente: usuario
  (2026-12-09, fuera de alcance)
- Prioridad P2. — fuente: usuario (2026-12-09)

## Buenas prácticas exigidas
- Tests: Test-First. Disposición del prado (escala y repetición) en unit tests;
  píxeles de la escena, contraste calculado en tests y fundido en widget tests.
- Diseño: `flutter-architecture`; el cielo, la disposición y las capas de las
  montañas se reutilizan, solo cambia la escena. Tokens solo en
  `lib/ui/core/theme/`.
- Accesibilidad: WCAG 2.1 AA, movimiento reducido, ≤ 3 destellos/s.
- Licencias: arte propio, registrado en `ASSETS_LICENSES.md`.
- Rendimiento: 60 fps en profile.
- Documentación: README y `specs/` actualizados.

## Definition of Done
- [ ] Boceto del prado (día y noche, compacto y expandido) aprobado por el usuario
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Capturas (claro/oscuro; feliz, triste, dormido) en el PR
- [ ] Arte registrado en `ASSETS_LICENSES.md`
- [ ] Revisión de `reviewer-agent`; CI en verde

## Fuera de alcance
- Selector de fondo o el prado para el zorro.
- Tocar las zanahorias o que el conejo las coma: si el conejito se queda corto como juguete.
- Ciclo de día y noche según la hora real.

## Handoff
`architect-agent` debe decidir:
- Cómo dar a cada mascota su escena reutilizando `LandscapeLayout`, `FoxSky`
  y las capas del paisaje del zorro.
