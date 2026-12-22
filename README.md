# Cinta Club 📼

**Cinta Club** es una aplicación Android para convertir fotos y videos en stickers con estética de videocámara VHS. Este proyecto parte de [oktanon/stickers-audio](https://github.com/oktanon/stickers-audio), del que conserva inicialmente el motor Flutter de edición, renderizado y procesamiento de audio.

> Estado: preparación de la identidad visual y rediseño de la experiencia principal. La interfaz Cinta Club está en desarrollo.

## La idea

Mete una foto o un video, elige un casete de sonido, ajusta el fragmento y graba tu sticker. Guarda tus creaciones en la videoteca y compártelas desde allí.

La experiencia visual toma referencias de las videocámaras y cintas VHS de los años noventa: visor cuadrado, scanlines, indicador REC, controles físicos y etiquetas de casete.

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

Tipografías previstas: Caveat para el título y VT323 para controles y textos de interfaz.

## Flujo principal previsto

1. Importar un video o una foto.
2. Previsualizar el contenido en el visor VHS.
3. Ajustar inicio y duración.
4. Elegir un casete de sonido o importar audio.
5. Activar o desactivar el efecto VHS.
6. Grabar y generar el sticker.
7. Guardarlo en la videoteca.
8. Compartirlo mediante las opciones disponibles en Android/WhatsApp.

## Base técnica

- Flutter y Dart.
- Renderizado de stickers a 512 × 512.
- Procesamiento de audio y video mediante componentes Flutter y nativos de Android.
- Se conservarán los módulos existentes siempre que sean compatibles con la experiencia y los requisitos de Cinta Club.

La entrega de stickers con sonido depende de mecanismos específicos del proyecto base y puede no ser compatible con todos los flujos o versiones de WhatsApp. Debe tratarse como una función experimental hasta completar pruebas reales en dispositivos y cuentas de prueba. No se presenta como una capacidad garantizada de la API oficial de WhatsApp.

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
