# Documentación: Compartir Evento con un Amigo (CU-E4)

## Decisión Técnica (TASK-37)
Tras analizar las alternativas, el equipo ha decidido implementar una **estrategia híbrida** para la compartición de eventos:
1. **Canal Online (Principal):** Uso del menú nativo del sistema operativo (WhatsApp, Telegram, Correo, etc.) mediante la librería `share_plus`. Es el método más natural y rápido a distancia.
2. **Canal Offline (Secundario/Local):** Generación de un código QR en pantalla con la información estructurada en JSON (`qr_flutter`). Ideal para compartir en persona dentro de la facultad, incluso sin cobertura.

## Detalles de Implementación (TASK-41)
- **Motivo de la elección:** Garantiza compatibilidad universal (cualquier app de mensajería) y añade resiliencia offline mediante QR, reutilizando la tecnología investigada en la entrega anterior (NPP1-15).
- **Formato y Datos compartidos:** 
  - *Online (Texto plano):* "¡Hola! Te comparto este evento: [TÍTULO] - [FECHA]. [DESCRIPCIÓN BREVE]. [URL si existe]".
  - *Offline (QR / JSON):* Un objeto JSON ligero con los campos clave: `{"id": "...", "titulo": "...", "fecha": "...", "url": "..."}`. Permite que la app receptora parsee el evento independientemente de la URL.
- **Dependencias necesarias:** 
  - `share_plus: ^10.0.0`
  - `qr_flutter: ^4.1.0`
- **Limitaciones conocidas:** El escaneo del QR asume que el usuario receptor tiene la aplicación instalada (o un lector de QR genérico que mostrará el JSON). 
- **Pasos para comprobar (QA):**
  1. Abrir un evento **con URL** e intentar compartir: verificar que el texto incluye el enlace.
  2. Abrir un evento **sin URL** e intentar compartir: verificar que no hay fallos y el texto se ajusta correctamente.
  3. Comprobar que el QR se genera y su lectura devuelve un JSON válido.