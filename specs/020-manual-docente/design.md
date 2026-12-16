# Plan 020 — Manual del docente: diseño visible

## 1. Puntos de entrada
- **Vista inicial** (`StartBody`): bajo «Empezar a escuchar» (o bajo el
  mensaje de permiso), a `AppSpacing.md`, va un botón de texto centrado
  «¿Cómo funciona? Ver el manual» con `titleMedium`, en `accent`, sin
  fondo, de alto mínimo 48 y con anillo de foco de `Pressable`. Es menos
  destacado que la cápsula principal.
- **Ajustes** (`SettingsPanel`): una sección «AYUDA» (`SettingsSection`)
  con una fila «Manual de uso»: icono `menu_book_rounded` en `accent` a la
  izquierda, texto `titleMedium`, `chevron_right_rounded` en
  `labelSecondary` a la derecha y alto mínimo 48. Va justo antes de
  «Restablecer ajustes». Se lee como botón: «Manual de uso, botón».

## 2. Pantalla del manual
- `Scaffold` con el fondo de la app. La `LargeTitleBar` es fija arriba,
  con «Manual de uso» (`headlineLarge`, escala máxima 130 % como Ajustes) y
  «Cerrar» (`LabeledControlButton`, `close_rounded`). Si no caben en una
  línea, «Cerrar» baja a la siguiente (`Wrap`).
- Debajo hay una sola página con scroll:
  1. **Índice** «En este manual»: tarjeta `groupFill` con una fila por
     sección: texto `bodyLarge` en `labelPrimary` y `chevron_right_rounded`
     en `labelSecondary`, con alto mínimo 48. En la implementación se pasó
     de `accent` a `labelPrimary`, porque `accent` sobre `groupFill` en
     claro da 4,24:1 (< 4,5:1, lo detectó `textContrastGuideline`).
  2. **Secciones**: título `titleLarge` como encabezado de Semantics, y
     después los pasos. Cada paso es un párrafo `bodyLarge`, con su icono
     (22, `labelSecondary`, `ExcludeSemantics`) a la izquierda cuando lo
     tiene. Entre secciones hay `AppSpacing.xxl`.
- **Compacto (< 840):** márgenes `AppSpacing.screenCompact`. **Expandido
  (≥ 840):** columna centrada de ancho máximo `AppSpacing.manualMaxWidth`
  (680).
- **Movimiento:** la transición de página es la de la plataforma, y no hay
  ninguna con movimiento reducido. El salto del índice dura
  `MotionTokens.fade`, o es instantáneo con movimiento reducido.
- **Foco y teclado:** «Cerrar» va primero, después el índice y luego nada
  más (los párrafos no son enfocables). Esc cierra. Al cerrar, el foco
  vuelve al enlace o a la fila que abrió el manual.
- **Contraste:** solo se usan tokens existentes (`label`, `labelSecondary`,
  `accent` y `groupFill`), que ya cumplen AA en claro y oscuro (tests de
  `app_colors`).

## 3. Texto del manual (ES; EN es su traducción)
Tuteo, frases cortas y los nombres de los controles tal como salen en la
app. `[icono]` = icono decorativo del paso.

**Primeros pasos y permiso del micro**
1. NoisyClass escucha el ruido del aula y lo muestra de 0 a 100. El grupo lo ve en la pantalla y recibe un aviso si hay demasiado ruido.
2. Pulsa «Empezar a escuchar». La primera vez, tu dispositivo te pide permiso para usar el micrófono: acéptalo.
3. `[mic_rounded]` Para apagar o encender el micrófono durante la clase, pulsa el botón del micrófono. Con el micrófono apagado no se mide nada.

**Leer el nivel y ajustar el umbral**
1. La barra de arriba muestra el nivel de ruido: 0 es silencio y 100, mucho ruido.
2. El umbral marca a partir de qué nivel hay demasiado ruido. Es la etiqueta «Umbral» que está sobre la barra. Empieza en 60.
3. Para cambiarlo, arrastra la etiqueta «Umbral» a izquierda o derecha. Tocar la barra no lo mueve. También puedes cambiarlo en Ajustes › Aviso › Umbral.
4. Si el aviso salta muy a menudo, sube el umbral. Si no salta nunca, bájalo.

**El aviso**
1. Si el ruido pasa del umbral durante un rato, aparece un mensaje grande, como «¡Shhh!», y suena un sonido.
2. `[settings_rounded]` En Ajustes › Aviso puedes activarlo o desactivarlo y elegir el sonido: Shh, Pitido o Sin sonido.
3. «Tiempo por encima» son los segundos que el ruido tiene que pasar del umbral antes de avisar (2 al principio). «Pausa entre avisos» son los segundos de espera hasta el siguiente aviso (5 al principio).
4. `[restart_alt_rounded]` El contador «Avisos» cuenta los avisos de la sesión. Para ponerlo a cero, pulsa el botón de reiniciar que tiene al lado y confirma.

**Estrellas**
1. `[star_rounded]` El grupo gana una estrella por cada rato de calma sin avisos: al principio, una cada 5 minutos.
2. Si salta un aviso, ese rato vuelve a empezar, pero las estrellas ganadas se quedan. Con el micrófono apagado, el rato se para.
3. En Ajustes › Estrellas puedes activarlas o desactivarlas y elegir cada cuánto se gana una. Para ponerlas a cero, pulsa el botón de reiniciar que hay junto al contador.

**Cuenta atrás**
1. `[timer_outlined]` Actívala en Ajustes › Cuenta atrás. Aparece una cinta de tiempo bajo la barra del ruido.
2. Toca el tiempo para abrir sus controles. Elige los minutos y los segundos, pulsa «Aplicar» y después «Empezar».
3. Desde ahí también puedes «Pausar», «Seguir» o «Reiniciar».
4. La cinta pasa de verde a ámbar y, al final, a rojo. Cuando se acaba, aparece «¡Tiempo!».

**Temas y mascotas**
1. En Ajustes › Animación › Tema eliges lo que ve el grupo: una mascota (Zorrito, Conejito, Elefantito, Pandita, Gatito, Pingüinito o Cervatillo) o bolas (Bolas de colores, Caras, Números u Ojos).
2. Las mascotas pasean felices si hay calma, se ponen tristes con el aviso y se duermen si apagas el micrófono.
3. Las bolas saltan más cuanto más ruido hay. «Sensibilidad» cambia cuánto saltan (el umbral no cambia) y «Número de bolas», cuántas hay.
4. «Fondo animado» mueve el paisaje de las mascotas. «Reducir movimiento» calma todas las animaciones.

**Pantalla completa y pantalla encendida**
1. `[fullscreen_rounded]` Pulsa «Pantalla completa» para que la app ocupe toda la pantalla, por ejemplo en la pizarra digital. Para salir, pulsa el mismo botón o la tecla Esc. Si no ves el botón, tu dispositivo no lo permite.
2. Mientras la app escucha, la pantalla no se apaga sola. Si tu navegador o dispositivo no puede mantenerla encendida, la app te lo avisa una vez.

**Elegir el micro**
1. Si tienes varios micrófonos conectados, elige cuál usar en Ajustes › Micrófono. El cambio es inmediato.
2. Si el micrófono elegido no está conectado, la app usa el predeterminado del sistema y te lo dice.
3. En iPhone y iPad, el micrófono lo elige el sistema.

**Apariencia e idioma**
1. En Ajustes › Apariencia eliges Claro, Oscuro o Sistema (igual que tu dispositivo).
2. En Ajustes › Idioma eliges Español, English o Sistema.
3. «Restablecer ajustes», al final de Ajustes, deja todos los ajustes como al principio.

**Privacidad**
1. `[lock_rounded]` El micrófono solo mide el nivel de ruido. Nada se graba ni se envía.
2. Lo único que se guarda son tus ajustes, en este dispositivo.

**Problemas frecuentes**
1. `[mic_off_rounded]` «Sin micrófono no se puede medir»: falta el permiso del micrófono. {pasos de esta plataforma, `permissionInstructions`} Después pulsa «Reintentar».
2. `[mic_external_off_rounded]` «No se ha encontrado ningún micrófono»: conecta un micrófono o comprueba que no lo está usando otra aplicación. Después pulsa «Reintentar».
3. «Se ha desconectado el micrófono»: comprueba que está conectado y pulsa «Reintentar».
4. No suena el aviso: comprueba que en Ajustes › Aviso › Sonido no está elegido «Sin sonido» y que el volumen del dispositivo está alto.
5. *(solo web)* `[public_off_rounded]` «Este navegador no puede usar el micrófono»: abre NoisyClass en una versión reciente de Chrome, Edge, Firefox o Safari.

En web, `deniedWeb` ya termina en «…y pulsa Reintentar». Por eso el paso 1
solo añade «Después pulsa «Reintentar».» fuera de web (se cubre con un test).

**Textos de los enlaces:** «¿Cómo funciona? Ver el manual» / «How does it
work? Read the guide» · «Ayuda» / «Help» · «Manual de uso» / «User guide» ·
«En este manual» / «In this guide».
