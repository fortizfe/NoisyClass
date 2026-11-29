# HU-04 — Elegir el sonido de alerta
Plan: [README](README.md) · Jira: [NOISY-5](https://fortizfe.atlassian.net/browse/NOISY-5) · Prioridad: P2 · Puntos: 3 · Labels: alerta, audio
Clientes: web, macOS, Windows, Linux, Android, iOS

## Contexto y valor
Si el grupo no está mirando la pantalla, un sonido ayuda a que se entere del
aviso. Debe poder elegirse o quitarse, porque hay actividades (exámenes) en las
que molestaría.

## Historias
- Como docente quiero elegir si el aviso suena con un pitido, con un "shh" o sin
  sonido, para adaptarlo a la actividad.

## Criterios de aceptación
- **Dado** el ajuste de sonido, **cuando** lo abro, **entonces** puedo elegir
  "Pitido", "Shh" o "Sin sonido" / "Beep", "Shh", "No sound". La opción elegida se
  anuncia al lector de pantalla y se puede cambiar con el teclado.
- **Dado** el sonido "Shh" y el idioma ES o EN, **cuando** salta un aviso de HU-03,
  **entonces** suena un "shh" (con al menos una variante por idioma si las fuentes
  CC0 lo permiten) al mostrarse el mensaje.
- **Dado** el sonido "Pitido", **cuando** salta un aviso, **entonces** suena un
  pitido corto.
- **Dado** "Sin sonido", **cuando** salta un aviso, **entonces** no suena nada y el
  aviso visual se mantiene igual.
- **Dado** que se elige una opción, **cuando** la selecciono, **entonces** suena una
  vista previa breve (excepto en "Sin sonido").
- **Dado** que el sonido de alerta se reproduce, **cuando** suena, **entonces** el
  propio sonido no dispara un nuevo aviso (la pausa de HU-03 lo cubre y se
  verifica con un test).
- **Dado** el navegador web, **cuando** el primer sonido necesita una interacción
  previa del usuario, **entonces** el gesto de "Empezar a escuchar" de HU-01 deja
  el audio habilitado y el primer aviso suena.
- **Dado** el dispositivo en silencio o con el volumen a 0, **cuando** salta un
  aviso, **entonces** la app no falla y el aviso visual se mantiene.
- **Dado** cualquier sonido incluido, **cuando** se revisa el repositorio,
  **entonces** existe un registro de su fuente, autor y licencia CC0.

## Dependencias
Bloqueada por: HU-03 · Bloquea a: —

## Decisiones confirmadas
- Opciones: pitido, "shh" o ninguno. — fuente: usuario (2026-11-29)
- Sonidos sacados de librerías CC0, con la fuente y la licencia registradas. — fuente: usuario
- Idiomas ES y EN. — fuente: usuario
- Opción por defecto: **"Shh"** en todas las plataformas. — fuente: usuario (2026-11-29)
- Banco de sonidos: **Freesound** (freesound.org), solo sonidos con licencia "Creative Commons 0" (CC0 1.0). La licencia se verificó en cada página el 2026-11-29. Un "shh" es igual en ES y EN, así que se usan los mismos ficheros en ambos idiomas. — fuente: usuario (delegó la elección) + verificación

### Sonidos seleccionados (Freesound, CC0 1.0)
| Uso | Título | Autor | ID / URL | Duración | Formato original |
|-----|--------|-------|----------|----------|------------------|
| Shh variante 1 | "Shush!" | OwlStorm | 151224 · https://freesound.org/people/OwlStorm/sounds/151224/ | 0,547 s | WAV 44,1 kHz 16-bit estéreo |
| Shh variante 2 | "sh sound effect (voice shh)" | connerdrake98 | 701175 · https://freesound.org/people/connerdrake98/sounds/701175/ | 0,858 s | WAV 48 kHz 16-bit mono |
| Pitido | "Beep warning" | SamsterBirdies | 467882 · https://freesound.org/people/SamsterBirdies/sounds/467882/ | 1,716 s | OGG 44,1 kHz mono |

- Para cada aviso se elige al azar una de las dos variantes de "shh", como hace la referencia con sus dos "shush".
- Descartado: "Shhhhh Sounds.wav" de AryaNotStark (407632), porque su licencia es CC BY-NC 4.0 y no CC0.
- Reservas CC0 si alguno no sirve al probarlo:
  - "SHHHH SHHH Shush sound" de JohnsonBrandEditing (Freesound 243374, 20 s, habría que recortarlo).
  - "Beep of a Cash Register #1" de Joseph Sardin (BigSoundBank, CC0, 1 s).
- Al incorporarlos, el implementador los descarga (Freesound pide iniciar sesión), los convierte al formato que decida el architect y crea un registro de licencias en el repositorio con título, autor, URL, licencia CC0 y fecha. El crédito no es obligatorio en CC0, pero se incluye.

## Buenas prácticas exigidas
- Tests: Test-First (`test-first`). La selección y la reproducción se prueban con un reproductor falso (unit y widget).
- Diseño: `flutter-architecture` (la reproducción va detrás de un Service), SOLID, KISS, YAGNI y una clase por fichero.
- Accesibilidad: el sonido es un complemento y nunca el único canal; el control es accesible por teclado y lector de pantalla.
- Licencias: solo CC0, registradas en el repositorio. Nada de bouncyballs.org.
- Privacidad: sin red, con los sonidos empaquetados como assets.

## Definition of Done
- [ ] Todos los criterios Given/When/Then pasan con tests automatizados
- [ ] Registro de licencias de los sonidos en el repositorio
- [ ] Probado en las 6 plataformas
- [ ] Buenas prácticas cumplidas y revisadas en el PR; CI en verde

## Fuera de alcance
- Subir sonidos propios: solo si los docentes lo piden.
- Control de volumen propio de la app (se usa el del sistema).

## Handoff
`architect-agent` debe elegir el paquete de audio. La opción por defecto ya está decidida: "Shh".
