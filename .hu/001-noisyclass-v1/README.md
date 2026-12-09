# NoisyClass v1 — Plan de desarrollo
Jira: Epic [NOISY-1](https://fortizfe.atlassian.net/browse/NOISY-1) en el proyecto `NOISY` — https://fortizfe.atlassian.net/jira/software/projects/NOISY/

## Objetivo
NoisyClass es una app Flutter que escucha el ruido ambiente y avisa de forma
animada y divertida cuando supera un umbral elegido. Toma como referencia
funcional bouncyballs.org, pero con nombre, arte, sonidos y textos propios.
- **Usuarios:** docentes en el aula y responsables de otros espacios compartidos
  (comedor, biblioteca, oficina, casa). La pantalla la ve todo el grupo. — fuente: usuario
- **Éxito:** el grupo ve en tiempo real su nivel de ruido frente al umbral y
  recibe un aviso claro (visual, en movimiento y opcionalmente sonoro) solo
  cuando el ruido se mantiene por encima. — fuente: usuario

## Contexto del proyecto
- Proyecto greenfield: `NoisyClass/` estaba vacío (sin código, CLAUDE.md ni git) a fecha 2026-11-29.
- Stack: Flutter. Plataformas: web, macOS, Windows, Linux, Android e iOS. — fuente: usuario
- Sin backend ni cuentas: todo es local y funciona sin conexión. — fuente: usuario
- Repositorio en GitHub (aún por inicializar) y CI en GitHub Actions. — fuente: usuario
- Distribución: la web se despliega en Vercel con previews por PR. Escritorio y móvil solo se ejecutan y compilan en local; las tiendas no entran. — fuente: usuario

### Referencia analizada: bouncyballs.org (código fuente, 2026-11-29)
- Usa el micrófono del navegador (getUserMedia + AnalyserNode). El volumen es la media del espectro. Todo se procesa en el navegador y no se envía audio.
- No tiene umbral explícito. La alerta salta cuando volumen × sensibilidad supera un valor fijo. Muestra un mensaje aleatorio unos 2 s y un sonido opcional (pitido o "shush").
- Ajustes: sensibilidad (0–200 %), número de bolas (25–250, con un máximo según el tamaño de pantalla), alerta on/off y sonido. Todo se guarda en localStorage.
- 5 temas: plástico, emoji (ruedan), números 1–10, burbujas (gravedad hacia arriba, se revientan) y ojos (ruedan).
- Interacción: arrastrar y lanzar con varios toques, tocar para rebotar e inclinar el dispositivo en móvil.
- Pantalla de inicio "Start bouncing", interruptor de micrófono, pausa en segundo plano y pantalla siempre encendida en móvil.
- No tiene medidor visible, historial, accesibilidad, i18n ni apps nativas: son las mejoras de NoisyClass.

## HUs
| HU | Título | Prioridad | Pts | Clientes | Depende de | Labels | Jira |
|----|--------|-----------|-----|----------|------------|--------|------|
| [HU-01](HU-01-escuchar-y-medir.md) | Empezar a escuchar y ver el nivel de ruido | P1 | 8 | todos | — | audio, plataforma | [NOISY-2](https://fortizfe.atlassian.net/browse/NOISY-2) |
| [HU-02](HU-02-bolas-que-rebotan.md) | Bolas de colores que rebotan con el sonido | P1 | 8 | todos | HU-01 | animación | [NOISY-3](https://fortizfe.atlassian.net/browse/NOISY-3) |
| [HU-03](HU-03-umbral-y-aviso.md) | Fijar un umbral y recibir el aviso | P1 | 8 | todos | HU-02 | alerta, animación | [NOISY-4](https://fortizfe.atlassian.net/browse/NOISY-4) |
| [HU-04](HU-04-sonido-de-alerta.md) | Elegir el sonido de alerta | P2 | 3 | todos | HU-03 | alerta, audio | [NOISY-5](https://fortizfe.atlassian.net/browse/NOISY-5) |
| [HU-05](HU-05-contador-de-avisos.md) | Ver y reiniciar el contador de avisos | P2 | 2 | todos | HU-03 | alerta | [NOISY-6](https://fortizfe.atlassian.net/browse/NOISY-6) |
| [HU-06](HU-06-ajustes-persistentes.md) | Ajustes guardados en el dispositivo | P1 | 5 | todos | HU-02 | ajustes | [NOISY-7](https://fortizfe.atlassian.net/browse/NOISY-7) |
| [HU-07](HU-07-jugar-con-las-bolas.md) | Jugar con las bolas | P2 | 5 | todos (inclinación: Android/iOS) | HU-02 | animación, interacción | [NOISY-8](https://fortizfe.atlassian.net/browse/NOISY-8) |
| [HU-08](HU-08-temas-caras-numeros-ojos.md) | Temas caras, números y ojos | P2 | 5 | todos | HU-02 | animación, temas | [NOISY-9](https://fortizfe.atlassian.net/browse/NOISY-9) |
| [HU-09](HU-09-tema-burbujas.md) | Tema burbujas | P3 | 3 | todos | HU-07, HU-08 | animación, temas | [NOISY-10](https://fortizfe.atlassian.net/browse/NOISY-10) |
| [HU-10](HU-10-modo-aula.md) | Modo aula: pantalla completa y siempre encendida | P2 | 3 | todos | HU-02 | plataforma | [NOISY-11](https://fortizfe.atlassian.net/browse/NOISY-11) |
| [HU-11](HU-11-web-en-vercel.md) | NoisyClass web accesible por URL (Vercel) | P2 | 3 | web | HU-01 | web, entrega | [NOISY-12](https://fortizfe.atlassian.net/browse/NOISY-12) |
| [HU-12](HU-12-guia-docentes.md) | Guía breve para docentes | P3 | 2 | todos | HU-01…HU-11, HU-13 | docs | [NOISY-13](https://fortizfe.atlassian.net/browse/NOISY-13) |
| [HU-13](HU-13-tema-zorrito.md) | Tema Zorrito kawaii | P3 | 5 | todos | HU-03, HU-07, HU-08 | animación, temas | [NOISY-14](https://fortizfe.atlassian.net/browse/NOISY-14) |

## Orden de ejecución
1. HU-01 → HU-02 → HU-03 (camino crítico). HU-11 puede ir en paralelo justo después de HU-01.
2. Tras HU-03, en paralelo: HU-04 y HU-05.
3. Tras HU-02, en paralelo: HU-06, HU-07, HU-08 y HU-10.
4. Después de HU-07 y HU-08 van HU-09 y HU-13 (en paralelo), y HU-12 cierra el plan.

## Buenas prácticas del plan (aplican a todas las HUs) — fuente: usuario
- **Tests:** Test-First / TDD con la skill `test-first`: rojo, verde, refactor. Capas unit, widget e integration_test.
- **Arquitectura:** skill `flutter-architecture`, con capas View, ViewModel, Repository y Service, regla de dependencias, inyección de dependencias y una clase por fichero. Además SOLID, KISS y YAGNI.
- **Calidad:** lints estrictos (`flutter analyze` sin avisos), cobertura ≥ 80 %, CI en GitHub Actions (analyze, tests y build por plataforma en cada PR) y code review obligatorio en cada PR (`reviewer-agent` / `code-review-ponytail`).
- **Accesibilidad:**
  - WCAG 2.1 AA: contraste, escalado de texto, Semantics y objetivos táctiles de 44/48 px.
  - Movimiento reducido: se respeta el ajuste del sistema y hay un interruptor propio.
  - Nunca más de 3 destellos por segundo (WCAG 2.3.1).
  - La alerta nunca depende solo del color ni solo del sonido.
- **Privacidad y seguridad:**
  - El audio solo vive en memoria: se calcula el nivel y nunca se graba, se guarda ni se envía.
  - La app no hace ninguna llamada de red.
  - Solo se pide el permiso de micrófono, con explicación, y se gestiona la denegación.
  - Se revisan las licencias de dependencias y assets. Nada se copia de bouncyballs.org.
- **Rendimiento:** 60 fps con el máximo de bolas en dispositivos de gama media.
- **i18n:** todos los textos en español e inglés.
- **Diseño visual:** lo propone `architect-agent` con `flutter-design` y `apple-design` (no existe diseño previo) y lo valida el usuario.
- **Documentación:** README (cómo ejecutar y compilar en cada plataforma) y guía para docentes.

## Fuera de alcance
- Cuentas, backend y sincronización: solo si se necesitan ajustes compartidos entre dispositivos.
- Historial de sesiones y estadísticas o gráficas: cuando los docentes pidan seguir la evolución.
- dB reales con calibración: solo si se quiere usar como sonómetro de referencia.
- Publicación en tiendas (App Store, Google Play, Microsoft Store, Mac App Store) y firma para distribución: en un plan posterior.
- Analítica, anuncios y monetización: descartados en v1 por privacidad (menores).
- Idiomas distintos de ES y EN: cuando haya demanda.
- Copiar arte, sonidos, textos o nombre de bouncyballs.org: nunca.

## Decisiones confirmadas
- Medidor y umbral en una escala relativa 0–100, sin calibrar. — usuario
- La alerta salta si el nivel supera el umbral durante 2 s seguidos y después hay una pausa mínima de 5 s. Ambos tiempos son configurables (sostenido 0,5–10 s, pausa 0–30 s). — usuario
- Umbral 0–100, por defecto 60. Sensibilidad de la animación 10–200 %, por defecto 100 %. Bolas: mínimo 25 y máximo según pantalla (tope 250), por defecto automático según pantalla. — usuario
- Al superar el umbral: mensaje animado aleatorio, sonido opcional y reacción de las bolas (cambian de aspecto, salto grande y temblor). — usuario
- Mensajes: ES "¡Shhh!", "¡Demasiado ruido!", "¡Bajad la voz!"; EN "Shhh!", "Too noisy!", "Quiet, please!". — usuario
- Sonidos: pitido, "shh" o ninguno, sacados de librerías CC0, con fuente y licencia registradas. — usuario
- Banco elegido: Freesound (solo CC0 1.0). Shh: OwlStorm #151224 y connerdrake98 #701175. Pitido: SamsterBirdies #467882. Detalle en HU-04. — usuario (delegó la elección) + licencias verificadas el 2026-11-29
- Web en Vercel: la CLI ya tiene sesión iniciada con la cuenta `fortizfe-1407`, equipo "Fernando Ortiz's projects" (hobby). — verificado el 2026-11-29
- El contador de avisos es solo de la sesión y se reinicia a mano. — usuario
- Idioma: el del sistema (si no es ES ni EN, inglés), con selector manual en ajustes. — usuario
- Temas v1: bolas de colores, caras/emojis, números, ojos y burbujas. — usuario
- Tema Zorrito (HU-13, añadido el 2026-12-08): un zorrito kawaii dibujado en código, sin bolas, que pasea feliz, hace gracias y llora mientras el nivel está por encima del umbral tras un aviso. — usuario
- Interacciones: arrastrar y lanzar, tocar para rebotar, reventar burbujas e inclinar el dispositivo. — usuario
- Ajustes: umbral, sensibilidad, número de bolas, selector de micrófono, alerta on/off, sonido, tiempos, tema, movimiento reducido e idioma. Se guardan en el dispositivo. — usuario
- Pantalla: pantalla de inicio que pide el micrófono, pantalla completa, siempre encendida y pausa en segundo plano. — usuario
- App gratis, sin analítica. — usuario
- Estilo visual: minimalista, al estilo Apple (fondo neutro, materiales translúcidos, acentos de color). Lo concreta el architect y lo valida el usuario. — usuario (2026-11-29)
- Sonido por defecto: "Shh". El reinicio del contador se confirma con un diálogo. La guía va en Markdown en `docs/`. — usuario (2026-11-29)
- Proceso: repositorio público `fortizfe/NoisyClass`. Un PR por HU con CI y review (`reviewer-agent`); Claude fusiona con la CI en verde y sin bloqueantes. Windows y Linux se verifican con build y tests en CI, sin prueba manual. Los tickets de Jira se mueven (Por hacer → En curso → Hecho) con el enlace al PR. — usuario (2026-11-29)
- Jira: proyecto `NOISY` (creado por el usuario), Epic para el plan y Story ("Historia") por HU, story points Fibonacci y labels por área. — usuario
- En Jira, los story points van como label `sp-N` (y en la descripción), porque el campo "Story point estimate" no está activo en el proyecto. P1, P2 y P3 se mapean a las prioridades High, Medium y Low, y los labels van sin tildes (animacion, interaccion). — sincronización 2026-11-29

## Handoff
Siguiente paso: `architect-agent` con `HU-01-escuchar-y-medir.md`, y después
el resto en el orden de ejecución. Antes de diseñar UI, el architect debe
proponer la identidad visual de NoisyClass y validarla con el usuario.
