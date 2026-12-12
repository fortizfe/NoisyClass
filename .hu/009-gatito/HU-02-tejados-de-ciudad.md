# HU-02 — Tejados de ciudad (día, noche y cielo vivo)
Plan: [README](README.md) · Jira: [NOISY-48](https://fortizfe.atlassian.net/browse/NOISY-48) · Prioridad: P2 · Puntos: 3 · Labels: temas, animación
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
Con HU-01 el gato pasea por las montañas del zorro. Un paisaje propio, los
tejados de una ciudad con el gato paseando por lo alto de un muro, le da su
mundo y lo distingue a primera vista. Tiene todo lo que funcionó en las
otras escenas: día y noche, nubes, sol con cara y noche al dormir.

## Historias
- Como alumno quiero ver al gato paseando por un muro con los tejados de la
  ciudad detrás, para sentir que es un personaje distinto con su propio
  mundo.
- Como docente quiero que la escena se adapte al modo claro u oscuro y
  respete el contraste, para usarla en cualquier aula.

## Criterios de aceptación

### Boceto previo
- **Dado** esta HU, **cuando** empieza, **entonces** se presenta un boceto
  de los tejados (día y noche, con el gato encima, en compacto y en
  expandido) y el usuario lo aprueba antes de programar.

### Escena
- **Dado** el tema Gatito, **cuando** está activo, **entonces** el fondo son
  los tejados de una ciudad: un muro a lo ancho en primer plano, por cuya
  parte alta anda el gato, y detrás tejados con tejas, chimeneas y fachadas
  con ventanas en varias capas (más grandes y nítidas las de delante, más
  pálidas las del fondo), con el sol y las nubes del cielo común. Las otras
  mascotas siguen con sus paisajes.
- **Dado** el modo claro, **cuando** veo la escena, **entonces** es de día,
  con las ventanas apagadas. En modo oscuro es de noche, con luna con cara,
  estrellas, tonos apagados y algunas ventanas con luz cálida fija (sin
  parpadeo). Al cambiar de modo, el fundido es suave.
- **Dado** cualquier tamaño de ventana (compacto, expandido o muy ancho),
  **cuando** veo la escena, **entonces** se escala y se repite como los otros
  paisajes: sin cortes en el cielo, sin costuras y sin huecos.
- **Dado** el gato sobre la escena, **cuando** lo veo, **entonces** apoya en
  lo alto del muro y su silueta destaca a ≥ 3:1. Nada de la escena lo tapa.
- **Dado** el selector, **cuando** veo la vista previa del Gatito,
  **entonces** muestra al gato sobre su muro con los tejados, de día o de
  noche según el modo.

### Cielo vivo (igual que las otras mascotas)
- **Dado** «Fondo animado» activado y sin movimiento reducido, **cuando**
  pasa el tiempo, **entonces** las nubes se desplazan despacio y vuelven a
  entrar sin saltos.
- **Dado** el ánimo del gato, **cuando** cambia, **entonces** el sol o la
  luna cambian de cara con una transición suave.
- **Dado** el modo claro y el gato dormido, **cuando** se duerme,
  **entonces** la escena pasa poco a poco a la noche (con el mismo tope que
  las otras mascotas), las ventanas se iluminan con el mismo fundido, y
  vuelve al día al despertar.
- **Dado** «Fondo animado» desactivado o movimiento reducido, **cuando** veo
  la escena, **entonces** está quieta, con cara sonriente y de día en modo
  claro.

### Contraste, accesibilidad y rendimiento
- **Dado** el aviso, los avisos del micro y el panel de ajustes sobre la
  escena, **cuando** los veo en claro, en oscuro y en la noche al dormir,
  **entonces** cumplen AA (4,5:1 en texto y 3:1 en elementos).
- **Dado** un lector de pantalla, **cuando** cambia el cielo, **entonces** no
  se anuncia nada (es decorativo).
- **Dado** cualquier animación de la escena, **cuando** se mueve,
  **entonces** nunca hay más de 3 destellos por segundo (las ventanas no
  parpadean).
- **Dado** la escena animada con el gato, **cuando** mido en profile,
  **entonces** se mantienen 60 fps. La escena se repinta solo cuando cambia
  (en capas separadas, como los otros paisajes).

## Dependencias
Bloqueada por: HU-01 (el tema Gatito). · Bloquea a: nada.

## Decisiones confirmadas
- Paisaje propio: tejados de ciudad; el gato anda por lo alto de un muro a
  lo ancho, con tejados y chimeneas en capas detrás. — fuente: usuario
  (2026-12-11)
- Ventanas con luz cálida fija de noche (modo oscuro y noche al dormir),
  sin parpadeo. — fuente: usuario (2026-12-11)
- Día y noche según el modo, con el mismo cielo vivo que las otras mascotas.
  — fuente: usuario (2026-12-11, «todo igual»)
- Las otras mascotas conservan sus paisajes y no hay selector de fondo. —
  fuente: usuario (2026-12-11, fuera de alcance)
- Prioridad P2. — fuente: usuario (2026-12-11)

## Buenas prácticas exigidas
- Tests: Test-First.
  - Los colores y el contraste se calculan en tests de tokens.
  - Se comprueban los píxeles de la escena (ancha y alta, día y noche,
    ventanas apagadas y encendidas), la repetición sin costuras y la noche
    al dormir.
  - La vista y el selector van en widget tests.
- Diseño: `flutter-architecture`. La escena es una `LandscapeScenery` más
  del paisaje común (comparte cielo, disposición y capas). Tokens solo en
  `lib/ui/core/theme/`.
- Accesibilidad: WCAG 2.1 AA, movimiento reducido, ≤ 3 destellos/s.
- Seguridad y privacidad: sin red ni disco.
- Licencias: arte propio, registrado en `ASSETS_LICENSES.md`.
- Rendimiento: 60 fps en profile.
- Documentación: README y `specs/`.

## Definition of Done
- [x] Boceto de los tejados (día y noche, compacto y expandido) aprobado por el usuario (2026-12-11)
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Capturas en el PR (claro y oscuro; feliz, triste y dormido) y medida de fps
- [ ] Arte registrado en `ASSETS_LICENSES.md`
- [ ] Revisión de `reviewer-agent`; CI en verde

## Fuera de alcance
- Selector de fondo, o los tejados para otras mascotas.
- Que el gato salte a los tejados o interactúe con la escena.
- Ventanas que se encienden y apagan o parpadean.
- Ciclo de día y noche según la hora real.

## Handoff
`architect-agent`: la escena es una `LandscapeScenery` nueva con su paleta,
como `bamboo_scenery.dart`. Debe decidir cómo encaja el muro como suelo (la
línea donde apoya la mascota) y si las ventanas encendidas necesitan
colores propios fuera de `LandscapePalette`.
