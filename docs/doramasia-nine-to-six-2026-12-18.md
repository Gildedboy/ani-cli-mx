# Doramasia: Nine to Six / S1E1 / SUB — 2026-12-18

La CLI 3.0.12 pudo fallar con un mensaje genérico de idioma por dos causas
observadas: VOE devuelve HLS cuyos segmentos responden HTTP 403, y la API
publica diferentes subconjuntos de hosts en peticiones del mismo episodio.
Algunas respuestas no incluyen ninguno de los hosts soportados previamente.
No implica ausencia de subtítulos ni caída total del proveedor.

| Host | Evidencia | Integración |
| --- | --- | --- |
| Streamtape, ID 8309 | Reproduce en Chromium; extracción HTTP sin cookies permite decodificar un fotograma H.264 y audio AAC en mpv Linux y mpv.exe Windows. | Agregado a CLI y proveedor compartido móvil/TV; se conserva referrer, SUB y MIME MP4. |
| Primeload, ID 4721 | Iframe y sesión de navegador; API de atestación, fingerprint, manifiestos y segmentos firmados. Se recibieron datos HLS en Chromium, pero la prueba no confirmó avance del video ni reproducción independiente. | No agregado. No se reproducen verificaciones o firmas privadas del host. |
| Dood/do7go, ID 7286 | HTTP 403 y comprobación Cloudflare en petición directa y Chromium de esta prueba. | No agregado. |
| Byse, ID 958695 | La página cargó detalles/settings y mostró un control de verificación; no se obtuvo una fuente ni se confirmó reproducción. | No agregado. |
| VOE, ID 1230 | Algunas fuentes decodifican; otras peticiones del mismo episodio devuelven CDN 403. | Conservado como fallback; fallo identificado sin atribuirlo automáticamente al idioma. |

El parser Streamtape interpreta sólo la concatenación literal y los pasos
substring que publica botlink; no ejecuta JavaScript remoto ni acepta los
links señuelo. Valida dominio y ruta antes de emitir la URL firmada intacta.
La CLI valida un fotograma antes de marcar una fuente como reproducible.
Android valida respuesta parcial de video y declara MIME video/mp4; esto no
prueba decodificación Media3 en un dispositivo físico.

Ambas implementaciones refrescan una vez el catálogo tras agotar los mirrors,
sin cambiar de título, episodio o idioma. Esto aumenta las alternativas cuando
la API rota hosts, pero no garantiza disponibilidad de un host concreto.

Regresiones: parser y destinos inválidos; despacho del servidor 8309; MIME,
referrer y Range Android; renovación tras 403 simulado; segundo catálogo que
incorpora Streamtape; agotamiento sin falsos candidatos. Las pruebas Android
se ejecutan en móvil y TV. No hay dispositivo físico conectado.

Evidencia temporal: /tmp/ani-host-validation, /tmp/ani-streamtape-direct.log,
/tmp/ani-streamtape-windows-check.log, /tmp/ani-nine-diagnostic-windows.log.
