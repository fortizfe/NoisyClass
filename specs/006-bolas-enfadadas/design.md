# Plan 006 — Bolas enfadadas: diseño de interacción

Sin cambios visuales: ni dibujos, ni colores, ni layout, ni tokens, ni
textos. Cambia **cuánto dura** el aspecto enfadado que ya existe
(`specs/001-noisyclass-v1/design.md` §5, §7 y §9).

## 1. Estados del humor de las bolas
| Estado | Entra cuando | Sale cuando |
|---|---|---|
| Tranquilas | inicio; 1 s seguido con el nivel ≤ umbral (`isOverThreshold` falso); aviso desactivado; sin escuchar; el playground aparece tras una mascota | salta un aviso |
| Enfadadas | salta un aviso (aviso activado y escuchando) | ver «Tranquilas» |

- Rebote en el umbral: bajar < 1 s y volver a subir no calma; la cuenta del
  segundo empieza de nuevo al volver a bajar.
- No hay duración mínima: si el ruido baja enseguida, se calman 1 s después
  aunque el mensaje del aviso (2 s) siga en pantalla.
- Cambio de tema: bolas → bolas conserva el humor (dibujo de enfado del
  tema nuevo); mascota → bolas sale tranquilo.

## 2. Línea de tiempo (ruido sostenido)
```
nivel   ████████████████████████████▁▁▁▁▁▁▁▁▁▁▁
aviso        ▲ (salta)          ▲ (5 s después)
mensaje      [── 2 s ──]        [── 2 s ──]
salto+temb.  ▲                  ▲
humor   calm ├─────────── angry ─────────────┤← 1 s →┤ calm
```

## 3. Movimiento
| | Normal | Movimiento reducido (sistema o app) |
|---|---|---|
| Al saltar el aviso | cara enfadada + salto contra la gravedad + temblor 500 ms | solo cara enfadada |
| Entre avisos | solo la cara (sin saltos ni temblores extra) | igual |
| Vuelta a la calma | cambio de sprite instantáneo, como hoy | igual |

- Sin animación nueva de entrada/salida del enfado: un cambio de cara
  instantáneo es el comportamiento aprobado en el plan 001 y se mantiene.
- Temas que ruedan (Caras, Ojos): la cara enfadada va derecha todo el
  tiempo que dura el enfado (`PlaygroundPainter`, sin cambios); al calmarse
  vuelven a girar con la bola.
- Dormir: con las bolas quietas el playground no simula frames, aunque
  estén enfadadas; el cambio de humor repinta una vez.

## 4. Accesibilidad
- El enfado es un cambio de forma (cejas fruncidas; en Ojos párpado oblicuo
  y pupila pequeña), nunca solo de color: sin cambios.
- Lectores de pantalla: ningún anuncio nuevo; el playground sigue siendo un
  nodo decorativo y el aviso ya se anuncia.
- Contraste y tamaños: los del dibujo actual (claro y oscuro).

## 5. Layouts
Compacto (< 840) y expandido (≥ 840), claro y oscuro, y modo aula a
pantalla completa: idénticos al enfado actual, sin cambios de layout.

## 6. HU-02 — Mascotas: aparecer frente a cambiar de layout
Sin cambios visuales. Cambia **cuándo** la mascota «aparece» (se pone
contenta, sin temblor, postura y cielo en su sitio):

| Qué pasa | Antes | Con la HU-02 |
|---|---|---|
| Arranque con un tema de mascota | aparece | aparece |
| Bolas → mascota | aparece (olvida los avisos que no vio) | igual |
| Mascota → otra mascota | la nueva aparece | igual |
| Cruzar el breakpoint de 840 (girar el iPad, redimensionar, modo aula a pantalla completa) | aparecía: contenta en pleno ruido | **nada cambia**: triste mientras dure el ruido, temblor hasta el final, postura y cielo sin saltos |

- Vuelta a contenta: la regla de siempre (1 s seguido bajo el umbral).
- Movimiento reducido: igual, triste y sin temblor.
- Lectores de pantalla: ningún anuncio nuevo; un nodo decorativo, como ahora.
- Layouts: compacto y expandido, claro y oscuro, sin cambios de layout.
