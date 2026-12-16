# HU-02 — Bosque nevado navideño (día, noche, cielo vivo y nieve que cae)
Plan: [README](README.md) · Jira: [NOISY-80](https://fortizfe.atlassian.net/browse/NOISY-80) · Puntos: 5 · Prioridad: P2 · Labels: temas, animación, cervatillo
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
Con HU-01 el cervatillo pasea por las montañas del zorro. Un paisaje propio
y navideño le da su mundo y lo distingue a primera vista, con todo lo que
funcionó en las otras escenas (día y noche, nubes, sol con cara y noche al
dormir) y una novedad: nieve que cae.

## Historias
- Como alumno quiero ver al cervatillo trotando por un bosque nevado con un
  árbol de Navidad, regalos y una casita mientras cae la nieve, para sentir
  que es un personaje con su propio mundo.
- Como docente quiero que la escena se adapte al modo claro u oscuro y
  respete el contraste y el movimiento reducido, para usarla en cualquier
  aula.

## Criterios de aceptación

### Boceto previo
- **Dado** esta HU, **cuando** empieza, **entonces** se presenta un boceto
  del bosque nevado (día y noche, con el cervatillo encima y la nieve
  cayendo, en compacto y en expandido) y el usuario lo aprueba antes de
  programar.

### Escena
- **Dado** el tema Cervatillo, **cuando** está activo, **entonces** el fondo
  es un bosque nevado: el cervatillo anda por la nieve en primer plano;
  detrás, en la capa media, un árbol de Navidad decorado (bolas y estrella),
  regalos envueltos bajo él y una casita de madera con nieve en el tejado,
  repetidos a lo ancho; y al fondo, abetos nevados en capas (más grandes y
  nítidos los de delante), con el sol y las nubes del cielo común. Las otras
  mascotas siguen con sus paisajes.
- **Dado** el modo claro, **cuando** veo la escena, **entonces** es de día,
  con las bolas del árbol sin brillo. En modo oscuro es de noche, con luna
  con cara, estrellas, tonos apagados y las luces del árbol y la ventana de
  la casita encendidas, fijas y cálidas. Al cambiar de modo, el fundido es
  suave.
- **Dado** cualquier tamaño de ventana (compacto, expandido o muy ancho),
  **cuando** veo la escena, **entonces** se escala y se repite como los
  otros paisajes: sin cortes en el cielo, sin costuras y sin huecos.
- **Dado** el cervatillo sobre la escena, **cuando** lo veo, **entonces**
  apoya en la nieve y su silueta destaca a ≥ 3:1 sobre cada color del
  paisaje (también el árbol, los regalos, la casita y los copos). Nada de la
  escena lo tapa.
- **Dado** el selector, **cuando** veo la vista previa del Cervatillo,
  **entonces** muestra al cervatillo sobre el bosque nevado, de día o de
  noche según el modo.

### Nieve que cae
- **Dado** «Fondo animado» activado y sin movimiento reducido, **cuando**
  pasa el tiempo, **entonces** caen despacio pocos copos grandes, de día y
  de noche, y al salir por abajo vuelven a entrar por arriba sin saltos.
- **Dado** «Fondo animado» desactivado o movimiento reducido, **cuando** veo
  la escena, **entonces** los copos se quedan quietos en el cielo.
- **Dado** la nieve que cae, **cuando** se mueve, **entonces** no tapa la
  lectura del medidor ni los avisos, y nunca hay más de 3 destellos por
  segundo.

### Cielo vivo (igual que las otras mascotas)
- **Dado** «Fondo animado» activado y sin movimiento reducido, **cuando**
  pasa el tiempo, **entonces** las nubes se desplazan despacio y vuelven a
  entrar sin saltos.
- **Dado** el ánimo del cervatillo, **cuando** cambia, **entonces** el sol o
  la luna cambian de cara con una transición suave.
- **Dado** el modo claro y el cervatillo dormido, **cuando** se duerme,
  **entonces** la escena pasa poco a poco a la noche (con el mismo tope que
  las otras mascotas) y vuelve al día al despertar.
- **Dado** «Fondo animado» desactivado o movimiento reducido, **cuando** veo
  la escena, **entonces** está quieta, con cara sonriente y de día en modo
  claro.

### Contraste, accesibilidad y rendimiento
- **Dado** el aviso, los avisos del micro y el panel de ajustes sobre la
  escena, **cuando** los veo en claro, en oscuro y en la noche al dormir,
  **entonces** cumplen AA (4,5:1 en texto y 3:1 en elementos).
- **Dado** un lector de pantalla, **cuando** cambia el cielo o cae la nieve,
  **entonces** no se anuncia nada (es decorativo).
- **Dado** la escena animada con el cervatillo y la nieve, **cuando** mido
  en profile, **entonces** se mantienen 60 fps; la escena se repinta solo
  cuando cambia (en capas separadas, como los otros paisajes).

## Dependencias
Bloqueada por: HU-01 (el tema Cervatillo). · Bloquea a: nada.

## Decisiones confirmadas
- Bosque nevado de abetos en capas, con árbol de Navidad, regalos y casita
  detrás de la franja por la que anda, repetidos a lo ancho; nada tapa a la
  mascota. — fuente: usuario (2026-12-15)
- Nieve que cae: pocos copos grandes y lentos, de día y de noche; quietos
  sin animación. — fuente: usuario (2026-12-15)
- Luces del árbol y ventana de la casita fijas y cálidas de noche, sin
  parpadeo. — fuente: usuario (2026-12-15)
- Día y noche según el modo, con el mismo cielo vivo que las otras
  mascotas; sin selector de fondo. — fuente: usuario (2026-12-15, «todo
  igual»)
- Prioridad P2. — fuente: usuario (2026-12-15)

## Buenas prácticas exigidas
- Tests: Test-First.
  - Colores y contraste en tests de tokens (con los detalles grandes: árbol,
    regalos, casita y copos, para la silueta del cervatillo).
  - Píxeles de la escena (ancha y alta, día y noche), repetición sin
    costuras y noche al dormir.
  - Copos: posición determinista según el tiempo, bucle sin saltos y quietos
    con movimiento reducido o sin «Fondo animado».
  - Vista y selector en widget tests.
- Diseño: `flutter-architecture`. La escena es una `LandscapeScenery` más
  del paisaje común (comparte cielo, disposición y capas). Tokens solo en
  `lib/ui/core/theme/`. SOLID, KISS y YAGNI.
- Accesibilidad: WCAG 2.1 AA, movimiento reducido, ≤ 3 destellos/s.
- Seguridad y privacidad: sin red ni disco.
- Licencias: arte propio, registrado en `ASSETS_LICENSES.md`.
- Rendimiento: 60 fps en profile.
- Documentación: README y `specs/`.

## Definition of Done
- [ ] Boceto del bosque nevado (día y noche, compacto y expandido) aprobado por el usuario
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Gates en verde (format, analyze, cobertura ≥ 80 %, CI)
- [ ] Capturas en el PR (claro y oscuro; feliz, triste y dormido; nieve cayendo) y medida de fps
- [ ] Arte registrado en `ASSETS_LICENSES.md`
- [ ] Review `code-review-ponytail --post` en el PR

## Fuera de alcance
- Selector de fondo, o el bosque nevado para otras mascotas.
- Que el cervatillo interactúe con la escena (abrir regalos).
- Luces que parpadean o cambian de color; humo de chimenea animado.
- Nieve que se acumula o ventisca; ciclo de día y noche según la hora real.

## Handoff
`architect`: la escena es una `LandscapeScenery` nueva con su paleta, como
`ice_floe_scenery.dart` y `rooftops_scenery.dart`. Debe decidir cómo se
dibujan árbol, regalos y casita (paleta de detalles fuera de
`LandscapePalette`), y dónde viven los copos que caen (capa propia del
paisaje animada con el reloj del cielo vivo, determinista) sin romper el
repintado por capas.
