# HU-02 — La mascota sigue triste al cambiar de layout
Plan: [README](README.md) · Jira: [NOISY-33](https://fortizfe.atlassian.net/browse/NOISY-33) · Prioridad: P2 · Puntos: 1 · Labels: bolas-enfadadas
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
En la revisión de la HU-01 (PR #28) apareció un fallo en las bolas: cruzar el
breakpoint de 840 volvía a montar la vista y las calmaba en pleno ruido. Las
mascotas tienen el mismo fallo. `PetView` llama a `PetViewModel.show()` la
primera vez que se monta (`lib/ui/pet/widgets/pet_view.dart`,
`didChangeDependencies`). Como `MainCompactLayout` y `MainExpandedLayout` son
widgets distintos, cruzar el breakpoint la vuelve a montar. Esto pasa al girar
un iPad, al redimensionar la ventana o al pasar a pantalla completa en modo
aula desde una ventana estrecha. `show()` pone la mascota contenta
(`AlertUpset.reset()`), corta el temblor y reinicia la postura y el cielo. El
grupo ve una mascota contenta aunque siga el ruido.

## Historias
- Como docente quiero que la mascota siga triste mientras dura el ruido
  aunque gire la tableta o cambie el tamaño de la ventana, para que el grupo
  reciba siempre el mismo mensaje.

## Criterios de aceptación

### Cambio de layout
- **Dado** una mascota triste con el ruido por encima del umbral,
  **cuando** la ventana cruza el breakpoint de 840 (de compacto a expandido o
  al revés), **entonces** sigue triste y vuelve a estar contenta con la regla
  de siempre: 1 s seguido por debajo del umbral.
- **Dado** una mascota temblando tras un aviso, **cuando** se cruza el
  breakpoint, **entonces** el temblor no se corta antes de tiempo.
- **Dado** una mascota en cualquier postura (andando, haciendo un truco,
  triste, dormida), **cuando** se cruza el breakpoint, **entonces** la
  postura y el cielo no saltan a su estado inicial.
- **Dado** el modo aula, **cuando** se pasa a pantalla completa desde una
  ventana estrecha con la mascota triste, **entonces** sigue triste.

### Aparecer en pantalla (sin cambios)
- **Dado** un tema de bolas y un aviso reciente con el ruido todavía alto,
  **cuando** cambio a un tema de mascota, **entonces** la mascota sale
  contenta (olvida los avisos que no vio) y se pone triste con el siguiente
  aviso.
- **Dado** una mascota triste, **cuando** cambio a otra mascota,
  **entonces** la nueva sale contenta, como ahora.
- **Dado** que la app arranca con un tema de mascota, **cuando** aparece,
  **entonces** está contenta, con la postura y el cielo en su sitio, como
  ahora.

### Accesibilidad y movimiento
- **Dado** movimiento reducido, **cuando** se cruza el breakpoint con la
  mascota triste, **entonces** sigue triste, sin temblor, como ahora.
- **Dado** un lector de pantalla, **cuando** se cruza el breakpoint,
  **entonces** no hay anuncios nuevos.

## Dependencias
Bloqueada por: HU-01 (PR #28; `AlertUpset` y el patrón del arreglo de las
bolas) · Bloquea a: —

## Decisiones confirmadas
- El fallo se arregla en una HU-02 del plan 006, con su propio PR. —
  fuente: usuario (2026-12-10)
- Entre dos mascotas, la nueva sale contenta, como ahora: solo se arregla el
  cambio de layout. — fuente: usuario (2026-12-10)
- Al pasar de un tema de bolas a una mascota, sale contenta, como ahora. —
  fuente: usuario (2026-12-10, plan 001 HU-13 y
  `lib/ui/pet/view_models/pet_view_model.dart`)
- Mismas buenas prácticas que el plan y Story en Jira bajo NOISY-31. —
  fuente: usuario (2026-12-10)
- Diseño: contador de vistas en `PetViewModel` (`show()` solo reinicia en la primera vista; `hide()` en `dispose`), en lugar del patrón de las bolas. — fuente: usuario (2026-12-10, aceptó la Decisión 5 de `specs/006-bolas-enfadadas/plan.md`)

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`). Primero un test en rojo en
  `main_screen_alert_test` (o equivalente de mascotas): mascota triste con
  ruido, ancho de 600 a 1000 y de 1000 a 600 → sigue triste. Unit del
  ViewModel: el cambio de tema de bolas a mascota y de mascota a mascota
  sigue reiniciando. Postura y cielo sin reinicio al cruzar el breakpoint.
- Diseño: `flutter-architecture`, SOLID, KISS y YAGNI. El mismo patrón que
  el arreglo de las bolas (commit `cc6cb52`), salvo que `architect-agent`
  justifique otro.
- Accesibilidad: WCAG 2.1 AA; movimiento reducido.
- Seguridad y privacidad: sin red ni disco.
- Errores y observabilidad: sin logs nuevos.
- Documentación: `specs/006-bolas-enfadadas/` (HU-02).

## Definition of Done
- [x] Todos los criterios Given/When/Then pasan con tests automatizados
- [x] Buenas prácticas exigidas cumplidas y revisadas
- [x] Quality gates en verde (format, analyze, cobertura ≥ 80 %, CI × 6)
- [x] Documentación actualizada

## Fuera de alcance
- Heredar la tristeza entre dos mascotas: descartado (sale contenta).
- Que los avisos dejen de empujar a las bolas ocultas mientras hay una
  mascota (ponytail de la HU-01): solo si se pide.
- Cambios de dibujo, del aviso o de la regla de `AlertUpset`.

## Handoff
`architect-agent` debe decidir:
- Dónde va el «olvidar al aparecer»: si se lleva al cambio de tema en
  ajustes (como las bolas) o se separa en `show()` lo que depende de
  aparecer de lo que depende de montarse. Cada mascota tiene su propio
  ViewModel en `PetModels`.
- Qué necesita reiniciarse de verdad al aparecer (`resetPosture`,
  `_sky.settle`) y qué no al cambiar de layout.
