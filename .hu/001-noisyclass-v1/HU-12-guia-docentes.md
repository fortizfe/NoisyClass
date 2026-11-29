# HU-12 — Guía breve para docentes
Plan: [README](README.md) · Jira: [NOISY-13](https://fortizfe.atlassian.net/browse/NOISY-13) · Prioridad: P3 · Puntos: 2 · Labels: docs
Clientes: todos (documento)

## Contexto y valor
Un docente que no ha visto la app debe poder ponerla en marcha y ajustarla en
pocos minutos y entender qué pasa con el micrófono (confianza en la privacidad
con menores).

## Historias
- Como docente quiero una guía corta en ES y EN, para empezar a usar NoisyClass
  y explicar a las familias que no se graba nada.

## Criterios de aceptación
- **Dado** la guía, **cuando** la leo, **entonces** explica en ES y EN:
  - cómo abrir la app en cada plataforma (URL web y builds locales);
  - cómo dar y recuperar el permiso de micrófono en cada plataforma;
  - qué significa la escala 0–100 y cómo elegir un umbral según la actividad;
  - cómo funcionan el aviso sostenido, la pausa, el sonido y el contador;
  - los temas y las interacciones;
  - el modo aula;
  - y una sección de privacidad: solo se mide el nivel, nada se graba ni se envía y no hay analítica.
- **Dado** la guía, **cuando** se revisa, **entonces** cada instrucción coincide con
  la app real (capturas actualizadas o pasos verificados) y es accesible
  (encabezados, texto alternativo en las imágenes y lenguaje claro).
- **Dado** el README, **cuando** lo abro, **entonces** enlaza a la guía.

## Dependencias
Bloqueada por: HU-01 a HU-11 · Bloquea a: —

## Decisiones confirmadas
- README y documentación de usuario en el alcance. — fuente: usuario (2026-11-29)
- Idiomas ES y EN. — fuente: usuario
- Formato: Markdown en `docs/guia-docentes.es.md` y `docs/teacher-guide.en.md`, con capturas, enlazados desde el README. — fuente: usuario (2026-11-29)

## Buenas prácticas exigidas
- Documentación de usuario con `docs-agent`.
- Accesibilidad del documento (estructura, alt text, contraste en las capturas).
- Exactitud: verificada contra la app.

## Definition of Done
- [ ] Guía en ES y EN en el repositorio, enlazada desde el README
- [ ] Revisada contra la app en al menos web y un móvil
- [ ] PR revisado

## Fuera de alcance
- Ayuda dentro de la app (tutorial interactivo): solo si se pide.
- Vídeos.

## Handoff
La guía va en Markdown en `docs/` (decidido). Se pasa directamente a `docs-agent` cuando HU-01 a HU-11 estén fusionadas.
