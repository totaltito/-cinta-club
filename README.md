# Cinta Club 📼

**Cinta Club** es una aplicación Android para convertir fotos y videos en stickers, con una interfaz inspirada en un reproductor VHS, un estéreo casetera y el rack de una TV de principios de los 2000.

Este proyecto parte de [oktanon/stickers-audio](https://github.com/oktanon/stickers-audio), del que conserva inicialmente el motor Flutter de edición, renderizado y procesamiento de audio.

> Estado: flujo principal de grabación conectado al recorte y editor originales. La importación de foto/video, la carga de audio propio, la selección de colección y el guardado del sticker están integrados; falta validar compilación y pruebas en dispositivo.

## La idea

Carga una foto o un video, importa tu propio sonido, ajusta el fragmento y graba tu sticker. Tus creaciones quedan guardadas como cintas VHS en la videoteca, representada como el mueble rack bajo una televisión de los 2000.

**Cinta Club no incluye sonidos preinstalados:** cada usuario carga sus propios archivos de audio.

La experiencia visual combina un reproductor VHS de sobremesa, una botonera de estéreo casetera y una videoteca-rack. El acabado tendrá pequeñas imperfecciones visuales —etiquetas levemente torcidas, marcas de uso y desalineamientos mínimos— sin afectar la legibilidad, los controles ni la accesibilidad.

## Plataforma e idioma

- Primera versión: Android.
- Interfaz: español.
- Apariencia: solo tema oscuro.
- Diseño: mobile-first, con una superficie de trabajo compacta.

## Dirección visual

| Elemento | Valor |
|---|---|
| Fondo | `#2b2a33` |
| Superficies | `#3d3b47` |
| Texto crema | `#eee9dc` |
| Texto oscuro | `#26242e` |
| Naranja VHS | `#ff8a1f` |
| Rojo REC | `#c92f25` / `#ff4b3e` |
| Bisel | `#15141a` |
| Canvas vacío | `#1b2a8f` |
| Blanco | `#ffffff` |

Tipografías incluidas en el repositorio: Lobster para la etiqueta de título y Roboto Mono para controles y textos. Se usan fuentes locales para que la interfaz no dependa de conexión de red.

## Flujo principal previsto

1. Importar un video o una foto al reproductor VHS.
2. Previsualizar y ajustar inicio y duración desde la botonera del estéreo casetera.
3. Cargar un archivo de sonido propio (sin biblioteca de audio preinstalada).
4. Activar o desactivar el efecto VHS.
5. Grabar y generar el sticker.
6. Guardarlo en la videoteca-rack.
7. Compartirlo mediante las opciones disponibles en Android/WhatsApp.

## Base técnica

- Flutter y Dart.
- Tipografías Caveat y VT323 mediante Google Fonts.
- Renderizado de stickers a 512 × 512.
- Procesamiento de audio y video mediante componentes Flutter y nativos de Android.
- Se conservarán los módulos existentes siempre que sean compatibles con la experiencia y los requisitos de Cinta Club.

La entrega de stickers con sonido depende de mecanismos específicos del proyecto base y puede no ser compatible con todos los flujos o versiones de WhatsApp. Debe tratarse como una función experimental hasta completar pruebas reales en dispositivos y cuentas de prueba. No se presenta como una capacidad garantizada de la API oficial de WhatsApp.

## Estado de implementación

- [x] Carcasa visual del reproductor VHS y canvas de previsualización.
- [x] Botonera estilo estéreo casetera.
- [x] Importación de video y foto con previsualización.
- [x] Importación de audio local del usuario, sin sonidos precargados.
- [x] Vista de videoteca con packs existentes como cintas en un rack.
- [x] Conectar «Grabar cinta» al recorte, editor, renderizado y guardado del motor original.
- [x] Incorporar scanlines opcionales al render final del sticker.
- [ ] Compilar en Android y completar pruebas de exportación en dispositivo.

La interfaz utiliza el motor de edición existente. El efecto VHS actual consiste en scanlines sutiles y se renderiza dentro del sticker cuando está activado. La compilación y las pruebas en dispositivo siguen pendientes.

## Desarrollo

La rama activa de desarrollo de la experiencia VHS es:

`feature/cinta-club-vhs`

La rama base actual del fork es `dev`.

Para preparar el entorno local, instala una versión compatible de Flutter y Android SDK y ejecuta:

```bash
flutter pub get
flutter run
```

Para generar un APK de prueba:

```bash
flutter build apk
```

Consulta también las instrucciones y requisitos heredados del proyecto base antes de compilar. Algunas funciones nativas pueden requerir herramientas adicionales del Android SDK/NDK.

## Proyecto de origen y licencia

Cinta Club es un trabajo derivado de [oktanon/stickers-audio](https://github.com/oktanon/stickers-audio). Se conserva el archivo `LICENSE` del proyecto base (GNU GPL v3). Los cambios derivados deberán respetar sus términos, mantener los avisos correspondientes y proporcionar el código fuente cuando corresponda.

Créditos y componentes de terceros se documentarán a medida que se consolide la versión de Cinta Club.
