# HU-11 — NoisyClass web accesible por URL (Vercel)
Plan: [README](README.md) · Jira: [NOISY-12](https://fortizfe.atlassian.net/browse/NOISY-12) · Prioridad: P2 · Puntos: 3 · Labels: web, entrega
Clientes: web

## Contexto y valor
Un docente puede usar NoisyClass desde el navegador del aula sin instalar nada.
Las previews por PR permiten revisar cada cambio en vivo.

## Historias
- Como docente quiero abrir NoisyClass desde una URL, para usarla en cualquier
  ordenador del aula.
- Como equipo queremos una URL de preview en cada PR, para revisar los cambios
  antes de fusionarlos.

## Criterios de aceptación
- **Dado** un PR en GitHub, **cuando** la CI pasa, **entonces** se despliega una
  preview del build web en Vercel y su URL aparece en el PR.
- **Dado** que se fusiona en la rama principal, **cuando** termina la CI, **entonces**
  la web de producción en Vercel se actualiza.
- **Dado** la URL de producción, **cuando** la abro en un navegador compatible,
  **entonces** funciona el flujo de HU-01 (inicio, permiso y medidor). El
  micrófono requiere HTTPS, que Vercel proporciona.
- **Dado** la web desplegada, **cuando** se inspecciona el tráfico de red tras la
  carga, **entonces** no hay peticiones más allá de los assets de la propia app:
  sin analítica, sin fuentes ni CDNs de terceros y sin enviar audio.
- **Dado** la web desplegada, **cuando** recargo una ruta interna, **entonces** carga
  la app (sin 404).
- **Dado** los secretos de despliegue, **cuando** se revisa el repositorio,
  **entonces** no hay tokens en el código: solo están en secretos de GitHub o Vercel.

## Dependencias
Bloqueada por: HU-01 (app y CI base) · Bloquea a: HU-12 (la guía enlaza la URL)

## Decisiones confirmadas
- Web en Vercel con previews por PR. Escritorio y móvil solo en local. — fuente: usuario (2026-11-29)
- CI en GitHub Actions. — fuente: usuario
- Sin red ni analítica. — fuente: usuario

## Buenas prácticas exigidas
- Tests: el pipeline ejecuta analyze y los tests antes de desplegar, y un smoke test de la URL de preview (carga e inicio).
- Seguridad: secretos fuera del repo, permisos mínimos del token y cabeceras de seguridad que el architect defina (CSP compatible con Flutter web).
- Privacidad: sin peticiones a terceros (verificado).
- Documentación: README con el proceso de despliegue.

## Definition of Done
- [ ] Preview por PR y producción funcionando
- [ ] Smoke test y verificación de red documentados en el PR
- [ ] Buenas prácticas cumplidas y revisadas en el PR; CI en verde

## Fuera de alcance
- Dominio propio: cuando se decida la marca final.
- PWA instalable u offline en web: solo si se pide.

## Handoff
`architect-agent` debe decidir cómo integrar Vercel con GitHub Actions (CLI
`--prebuilt` o integración Git) y qué cabeceras usar.
- Cuenta: la CLI de Vercel (v66.6.0; recomendado actualizar con
  `npm i -g vercel@latest`) tiene la sesión iniciada como `fortizfe-1407`, en el
  equipo "Fernando Ortiz's projects" (plan hobby). Verificado el 2026-11-29.
- El proyecto de Vercel aún no existe. Se crea y enlaza (`vercel link`) al
  implementar esta HU.
- El token para GitHub Actions lo crea el usuario en el panel de Vercel y lo
  guarda como secreto del repositorio. Es una acción suya, no del agente.
