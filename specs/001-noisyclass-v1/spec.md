# 001 — NoisyClass v1 · Spec

Fuente de verdad funcional: `.hu/001-noisyclass-v1/` (README + HU-01…HU-12, aprobadas por
el usuario el 2026-11-29). Este documento no repite los criterios BDD: los resume, fija
el alcance técnico y anota los valores por defecto que el architect ha tenido que elegir.
Si algo de aquí contradice una HU, gana la HU y hay que corregir este fichero.

Documentos hermanos: [plan.md](plan.md) (arquitectura) · [design.md](design.md)
(identidad visual, pendiente de validar por el usuario) · [tasks.md](tasks.md) (tareas por HU).

## Producto en una frase
App Flutter (web, macOS, Windows, Linux, Android, iOS) que escucha el micrófono, muestra
el nivel de ruido en una escala relativa 0–100 frente a un umbral, anima bolas que saltan
con el ruido y lanza un aviso visual + en movimiento + opcionalmente sonoro cuando el
ruido se mantiene por encima del umbral. Sin backend, sin red y sin analítica.

## Historias (resumen por HU)
| HU | Qué entrega | Pantallas/zonas afectadas |
|----|-------------|---------------------------|
| HU-01 | Proyecto Flutter de 6 plataformas, CI, README. Inicio → permiso → medidor 0–100, micro on/off, pausa en segundo plano, estados de error (denegado, sin micro, navegador no compatible, desconexión) | Inicio, Principal (medidor, interruptor) |
| HU-02 | Motor de física propio y render a 60 fps; tema "Bolas de colores"; número de bolas automático según área; recolocación al redimensionar; reposo sin CPU | Principal (área de juego) |
| HU-03 | Control de umbral sobre el medidor, detector sostenido (2 s) + pausa (5 s), aviso multimodal (mensaje, reacción de bolas, live region), movimiento reducido | Principal (medidor, overlay de aviso) |
| HU-04 | Sonido del aviso: "Shh" (por defecto), "Pitido", "Sin sonido"; vista previa; desbloqueo de audio web; registro de licencias CC0 | Ajustes, aviso |
| HU-05 | Contador de avisos de la sesión con reinicio confirmado | Principal (barra de controles) |
| HU-06 | Panel de ajustes completo y persistencia local; selector de micrófono; idioma; movimiento reducido propio; restablecer | Ajustes |
| HU-07 | Arrastrar/lanzar multitáctil, tocar para saltar, inclinación en Android/iOS | Área de juego |
| HU-08 | Temas Caras, Números, Ojos + selector con vista previa | Área de juego, Ajustes |
| HU-09 | Tema Burbujas (gravedad invertida, reventar y reaparecer, fondo acuático) | Área de juego, Ajustes |
| HU-10 | Pantalla completa (web/escritorio/inmersivo) y pantalla siempre encendida mientras escucha | Principal (barra de controles) |
| HU-11 | Despliegue web en Vercel desde GitHub Actions (preview por PR, producción en `main`), cabeceras de seguridad, sin terceros | CI |
| HU-12 | Guía para docentes ES/EN en `docs/` | Documentación |

## Alcance técnico fijado por el architect (defaults escritos)
Decisiones técnicas que las HUs delegaron; el razonamiento está en `plan.md`.

- **Escala 0–100**: −60 dBFS → 0 y −10 dBFS → 100, lineal en dB, con suavizado asimétrico
  (subida 80 ms, bajada 400 ms). Sin calibración por dispositivo.
- **Umbral**: vive en el medidor (control directo) y en Ajustes; ambos editan el mismo valor.
- **Contador**: en la barra de controles (compacto) y en la franja superior (expandido).
- **Ajustes**: hoja inferior en compacto; panel lateral derecho bajo la franja del medidor en expandido.
- **Atajos de teclado**: pantalla completa `F` en todas las plataformas con teclado, además de
  `⌃⌘F` en macOS y `F11` en Windows/Linux; `Esc` sale de pantalla completa y cierra ajustes/diálogos
  (primero lo que esté encima).
- **Bolas**: radio medio `clamp(√área / 45, 14, 30) × factor del tema`; máximo
  `clamp(⌊0,40·área / (π·r̄²·1,03)⌋, 25, 250)`; automático = `clamp(round(0,6·máximo), 25, máximo)`.
- **El sonido del propio aviso no cuenta**: mientras suena el sonido de alerta, el detector
  no acumula tiempo sostenido (cubre también la pausa de 0 s, que la HU-03 no cubría).
- **Inclinación**: solo apps nativas Android/iOS; se ignora si la inclinación en el plano de la
  pantalla es < 0,35 g (dispositivo plano sobre la mesa → gravedad normal hacia abajo).
- **Burbujas**: se revientan en *pointer-down* sobre la burbuja (respuesta inmediata); las
  burbujas no se arrastran.
- **Pantalla siempre encendida**: solo mientras se escucha y la app está visible.
- **Web**: build JS/CanvasKit con todos los recursos locales (`--no-web-resources-cdn`) y la
  fuente Roboto empaquetada (el motor web descarga Roboto de Google si no está en el manifiesto).
- **Windows y Linux**: verificados por build + tests en CI, sin prueba manual (README del plan).

## Fuera de alcance (v1)
Todo lo listado en "Fuera de alcance" del README y de cada HU sigue fuera. Añadidos del architect:
- Golden tests de los temas — cuando el arte esté estable tras la validación del usuario y haya
  regresiones visuales que los justifiquen (hoy el arte lo valida el usuario a ojo).
- Build web en Wasm (`--wasm`) — cuando `audioplayers` sea wasm-ready y el perfilado muestre que
  CanvasKit/JS no llega a 60 fps en gama media.
- Calibración del nivel por dispositivo (offset en dB) — si los docentes ven diferencias grandes
  entre equipos con el mismo umbral.
- Router (`go_router`) — cuando exista una segunda ruta real o deep links; hoy hay una sola pantalla
  con estados.
- Smoke test con navegador headless (Playwright) — si los checks HTTP de la preview no detectan
  algún fallo real de arranque.
- Abrir los ajustes del sistema desde la app (`app_settings`/`permission_handler`) — si los
  docentes no consiguen reactivar el permiso con las instrucciones escritas.

## Decisiones del usuario
Las preguntas abiertas se resolvieron el 2026-11-29: ver [plan.md](plan.md#decisiones-del-usuario-2026-11-29)
(D1–D10). Afectan a este spec:
- Identificador: `io.github.fortizfe.noisyclass`.
- Android: el diálogo de permiso es el del sistema; la explicación es la frase de la pantalla de inicio (HU-01 ajustada).
- Linux: dependencias de audio documentadas y avisadas en la app.
- Icono propio en HU-01; tema solo en Ajustes; marca del umbral atenuada con "Aviso desactivado" si la alerta está apagada (HU-03 ajustada).
- Acento de la UI: azul del sistema `#0066D6` / `#409CFF`.
