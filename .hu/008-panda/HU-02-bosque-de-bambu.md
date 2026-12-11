# HU-02 — Bosque de bambú (día, noche y cielo vivo)
Plan: [README](README.md) · Jira: [NOISY-45](https://fortizfe.atlassian.net/browse/NOISY-45) · Prioridad: P2 · Puntos: 3 · Labels: temas, animación
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
Con HU-01 el panda pasea por las montañas del zorro. Un paisaje propio, un
bosque de bambú, le da su mundo y lo distingue a primera vista. Tiene todo
lo que funcionó en las otras escenas: día y noche, nubes, sol con cara y
noche al dormir.

## Historias
- Como alumno quiero ver al panda en su bosque de bambú, para sentir que es
  un personaje distinto con su propio mundo.
- Como docente quiero que el bosque se adapte al modo claro u oscuro y
  respete el contraste, para usarlo en cualquier aula.

## Criterios de aceptación

### Boceto previo
- **Dado** esta HU, **cuando** empieza, **entonces** se presenta un boceto
  del bosque de bambú (día y noche, con el panda encima, en compacto y en
  expandido) y el usuario lo aprueba antes de programar.

### Escena
- **Dado** el tema Pandita, **cuando** está activo, **entonces** el fondo es
  un bosque de bambú con colinas verdes suaves, cañas de bambú en varias
  capas (más grandes y nítidas las de delante, más pálidas las del fondo) y
  algunas rocas y matas, con el sol y las nubes del cielo común. Las otras
  mascotas siguen con sus paisajes.
- **Dado** el modo claro, **cuando** veo el bosque, **entonces** es de día.
  En modo oscuro es de noche, con luna con cara, estrellas y tonos apagados.
  Al cambiar de modo, el fundido es suave.
- **Dado** cualquier tamaño de ventana (compacto, expandido o muy ancho),
  **cuando** veo el bosque, **entonces** se escala y se repite como los otros
  paisajes: sin cortes en el cielo, sin costuras y sin huecos.
- **Dado** el panda sobre el bosque, **cuando** lo veo, **entonces** apoya en
  el suelo de la escena y su silueta destaca a ≥ 3:1. Las cañas de delante
  no lo tapan.
- **Dado** el selector, **cuando** veo la vista previa del Pandita,
  **entonces** muestra al panda sobre su bosque, de día o de noche según el
  modo.

### Cielo vivo (igual que las otras mascotas)
- **Dado** «Fondo animado» activado y sin movimiento reducido, **cuando**
  pasa el tiempo, **entonces** las nubes se desplazan despacio y vuelven a
  entrar sin saltos.
- **Dado** el ánimo del panda, **cuando** cambia, **entonces** el sol o la
  luna cambian de cara con una transición suave.
- **Dado** el modo claro y el panda dormido, **cuando** se duerme,
  **entonces** el bosque pasa poco a poco a la noche (con el mismo tope que
  las otras mascotas) y vuelve al día al despertar.
- **Dado** «Fondo animado» desactivado o movimiento reducido, **cuando** veo
  el bosque, **entonces** está quieto, con cara sonriente y de día en modo
  claro.

### Contraste, accesibilidad y rendimiento
- **Dado** el aviso, los avisos del micro y el panel de ajustes sobre el
  bosque, **cuando** los veo en claro, en oscuro y en la noche al dormir,
  **entonces** cumplen AA (4,5:1 en texto y 3:1 en elementos).
- **Dado** un lector de pantalla, **cuando** cambia el cielo, **entonces** no
  se anuncia nada (es decorativo).
- **Dado** cualquier animación del bosque, **cuando** se mueve, **entonces**
  nunca hay más de 3 destellos por segundo.
- **Dado** el bosque animado con el panda, **cuando** mido en profile,
  **entonces** se mantienen 60 fps. El bosque se repinta solo cuando cambia
  (en capas separadas, como los otros paisajes).

## Dependencias
Bloqueada por: HU-01 (el tema Pandita). · Bloquea a: nada.

## Decisiones confirmadas
- Paisaje propio: bosque de bambú (colinas verdes suaves, cañas de bambú en
  varias capas, rocas y matas). — fuente: usuario (2026-12-10)
- Día y noche según el modo, con el mismo cielo vivo que las otras mascotas.
  — fuente: usuario (2026-12-10, «todo igual»)
- El bambú del paisaje es solo decorado: el panda no lo arranca. — fuente:
  usuario (2026-12-10)
- Las otras mascotas conservan sus paisajes y no hay selector de fondo. —
  fuente: usuario (2026-12-10, fuera de alcance)
- Prioridad P2. — fuente: usuario (2026-12-10)

## Buenas prácticas exigidas
- Tests: Test-First.
  - Los colores y el contraste se calculan en tests de tokens.
  - Se comprueban los píxeles de la escena (ancha y alta, día y noche), la
    repetición sin costuras y la noche al dormir.
  - La vista y el selector van en widget tests.
- Diseño: `flutter-architecture`. El bosque es una `LandscapeScenery` más
  del paisaje común (comparte cielo, disposición y capas). Tokens solo en
  `lib/ui/core/theme/`.
- Accesibilidad: WCAG 2.1 AA, movimiento reducido, ≤ 3 destellos/s.
- Seguridad y privacidad: sin red ni disco.
- Licencias: arte propio, registrado en `ASSETS_LICENSES.md`.
- Rendimiento: 60 fps en profile.
- Documentación: README y `specs/`.

## Definition of Done
- [ ] Boceto del bosque (día y noche, compacto y expandido) aprobado por el usuario
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Capturas en el PR (claro y oscuro; feliz, triste y dormido) y medida de fps
- [ ] Arte registrado en `ASSETS_LICENSES.md`
- [ ] Revisión de `reviewer-agent`; CI en verde

## Fuera de alcance
- Selector de fondo, o el bosque para otras mascotas.
- Que el panda arranque o mueva el bambú.
- Bambú que se mece con el viento: solo si la escena se queda quieta de más.
- Ciclo de día y noche según la hora real.

## Handoff
`architect-agent`: el bosque es una `LandscapeScenery` nueva con su paleta,
como `savanna_scenery.dart`. Debe decidir si necesita colores propios fuera
de `LandscapePalette`.
