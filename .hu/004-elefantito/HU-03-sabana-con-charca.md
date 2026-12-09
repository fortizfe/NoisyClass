# HU-03 — Sabana con charca (día, noche y cielo vivo)
Plan: [README](README.md) · Jira: [NOISY-27](https://fortizfe.atlassian.net/browse/NOISY-27) · Prioridad: P2 · Puntos: 3 · Labels: temas, animación
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
Con HU-02 el elefantito pasea por las montañas del zorro. Un paisaje propio,
una sabana con charca, le da su mundo y lo distingue a primera vista, con
todo lo que funcionó en las otras escenas: día y noche, nubes, sol con cara y
noche al dormir.

## Historias
- Como alumno quiero ver al elefantito en su sabana, para sentir que es un
  personaje distinto con su propio mundo.
- Como docente quiero que la sabana se adapte al modo claro u oscuro y
  respete el contraste, para usarla en cualquier aula.

## Criterios de aceptación

### Boceto previo
- **Dado** esta HU, **cuando** empieza, **entonces** se presenta un boceto de
  la sabana (día y noche, con el elefantito encima, compacto y expandido) y
  el usuario lo aprueba antes de programar.

### Escena
- **Dado** el tema Elefantito, **cuando** está activo, **entonces** el fondo
  es una sabana: colinas doradas suaves, acacias, una charca de agua y
  matorrales, con el sol y las nubes del cielo común. El zorro y el conejo
  siguen con sus paisajes.
- **Dado** el modo claro, **cuando** veo la sabana, **entonces** es de día;
  **y** en modo oscuro es de noche (luna con cara, estrellas, tonos
  apagados). Al cambiar de modo, el fundido es suave.
- **Dado** cualquier tamaño de ventana (compacto, expandido, muy ancho),
  **cuando** veo la sabana, **entonces** se escala y se repite como los otros
  paisajes: sin cortes en el cielo, sin costuras y sin huecos.
- **Dado** el elefantito sobre la sabana, **cuando** lo veo, **entonces**
  apoya en el suelo de la escena y su silueta destaca a ≥ 3:1.
- **Dado** el selector, **cuando** veo la vista previa del Elefantito,
  **entonces** muestra al elefante sobre su sabana, de día o de noche según
  el modo.

### Cielo vivo (igual que las otras mascotas)
- **Dado** «Fondo animado» activado y sin movimiento reducido, **cuando**
  pasa el tiempo, **entonces** las nubes se desplazan despacio y vuelven a
  entrar sin saltos.
- **Dado** el ánimo del elefantito, **cuando** cambia, **entonces** el sol o la
  luna cambian de cara con transición suave.
- **Dado** el modo claro y el elefantito dormido, **cuando** se duerme,
  **entonces** la sabana pasa gradualmente a la noche (con el mismo tope que
  las otras mascotas) y vuelve al día al despertar.
- **Dado** «Fondo animado» desactivado o movimiento reducido, **cuando** veo
  la sabana, **entonces** está quieta, con cara sonriente y de día en modo
  claro.

### Contraste, accesibilidad y rendimiento
- **Dado** el aviso, los avisos del micro y el panel de ajustes sobre la
  sabana, **cuando** los veo en claro, oscuro y la noche al dormir,
  **entonces** cumplen AA (4,5:1 texto, 3:1 elementos).
- **Dado** un lector de pantalla, **cuando** cambia el cielo, **entonces** no
  se anuncia nada (decorativo).
- **Dado** cualquier animación de la sabana, **cuando** se mueve, **entonces**
  nunca hay más de 3 destellos por segundo.
- **Dado** la sabana animada con el elefantito, **cuando** mido en profile,
  **entonces** se mantienen 60 fps; la sabana se repinta solo cuando cambia
  (capas separadas como los otros paisajes).

## Dependencias
Bloqueada por: HU-02 (el tema Elefantito). · Bloquea a: nada.

## Decisiones confirmadas
- Paisaje propio: sabana con charca (colinas doradas, acacias, charca,
  matorrales). — fuente: usuario (2026-12-09)
- Día y noche según el modo, con el mismo cielo vivo que las otras mascotas.
  — fuente: usuario (2026-12-09, «todo igual»)
- Las otras mascotas conservan sus paisajes; no hay selector de fondo. —
  fuente: usuario (2026-12-09, fuera de alcance)
- Prioridad P2. — fuente: usuario (2026-12-09)

## Buenas prácticas exigidas
- Tests: Test-First. Colores y contraste calculados en tests; píxeles de la
  escena (ancha y alta, día y noche), repetición sin costuras y noche al
  dormir; vista y selector en widget tests.
- Diseño: `flutter-architecture`; la sabana es una escena más del paisaje
  común (cielo, disposición y capas compartidos). Tokens solo en
  `lib/ui/core/theme/`.
- Accesibilidad: WCAG 2.1 AA, movimiento reducido, ≤ 3 destellos/s.
- Licencias: arte propio, registrado en `ASSETS_LICENSES.md`.
- Rendimiento: 60 fps en profile.
- Documentación: README y `specs/`.

## Definition of Done
- [ ] Boceto de la sabana (día y noche, compacto y expandido) aprobado por el usuario
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Capturas (claro/oscuro; feliz, triste, dormido) y fps en el PR
- [ ] Arte registrado en `ASSETS_LICENSES.md`
- [ ] Revisión de `reviewer-agent`; CI en verde

## Fuera de alcance
- Selector de fondo o la sabana para otras mascotas.
- Que el elefante beba de la charca o que el agua interactúe con la escena.
- Ciclo de día y noche según la hora real.

## Handoff
`architect-agent`: la sabana es una `LandscapeScenery` nueva con su paleta;
decidir si necesita colores propios fuera de `LandscapePalette`.
