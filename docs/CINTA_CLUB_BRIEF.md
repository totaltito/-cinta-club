# Cinta Club — Brief de producto y experiencia

**Documento de preparación**  
**Plataforma inicial:** Android  
**Idioma:** español  
**Estado:** definición visual y funcional

## 1. Concepto

Cinta Club transforma fotos y videos en stickers con apariencia de grabación VHS de los años noventa. La interfaz debe sentirse como una videocámara/casetera: directa, nostálgica, táctil y fácil de entender.

Microcopy de referencia:
- «Mete una cinta»
- «Rebobinando…»
- «Grabando cinta»
- «Cinta lista»

## 2. Pantalla principal: orden obligatorio

1. Título tipo etiqueta de cinta.
2. Visor/canvas cuadrado 512 × 512 dentro de un marco.
3. Controles en tres columnas: 📼 Video, 📷 Foto, ▶ Play.
4. Slider «Inicio __ s» con valor en vivo.
5. Slider «Duración __ s» con valor en vivo.
6. Sección «Casetes de sonido» con botones de selección.
7. Acción «🎙 Importar tu audio».
8. Checkbox «Grabar efecto VHS en el sticker».
9. Botón principal «● Grabar cinta».
10. Mensaje de estado.
11. Sección «Videoteca» con cintas guardadas.
12. Botón «Enviar a WhatsApp».

## 3. Sistema visual

### Colores permitidos

- Fondo de app: `#2b2a33`
- Superficies: `#3d3b47`
- Texto crema: `#eee9dc`
- Texto oscuro sobre superficies claras: `#26242e`
- Naranja VHS: `#ff8a1f`
- Rojo REC: `#c92f25` y `#ff4b3e`
- Bisel: `#15141a`
- Canvas vacío: `#1b2a8f`
- Blanco: `#ffffff`

No agregar otros colores de acento.

### Tipografía

- Título principal: Caveat 700, 34 px, estilo manuscrito/cursiva.
- Resto de interfaz: VT323, 20 px, monospace.
- Indicador REC: VT323, 24 px.
- Texto overlay del canvas: monospace, 38 px.

### Layout

- Mobile-first, una columna.
- Ancho máximo de contenido: 420 px.
- Padding horizontal: 12 px.
- Respetar safe areas del dispositivo.
- Tema exclusivamente oscuro.

## 4. Visor VHS

- Marco: borde de 10 px, color `#15141a`, radio 18 px, fondo negro.
- Canvas lógico: 512 × 512; adaptado al ancho disponible.
- Scanlines superpuestas, sin capturar eventos de puntero.
- Indicador REC en la esquina superior izquierda, rojo, con sombra negra.
- Estado vacío: pintar directamente en canvas el fondo `#1b2a8f` y el texto blanco «SIN CINTA».
- Efecto opcional: bandas oscuras semitransparentes cada 8 px, timestamp naranja «22 DIC 1996» abajo a la derecha y «● REC» rojo arriba a la izquierda.

El efecto debe aplicarse al contenido exportado solo si el usuario activa la opción; el overlay de previsualización no debe confundirse con el render final.

## 5. Comportamiento de controles

- Video: seleccionar un archivo de video compatible.
- Foto: seleccionar una imagen.
- Play: reproducir/pausar la previsualización cuando exista contenido.
- Inicio: ajustar el punto inicial del fragmento.
- Duración: ajustar la duración dentro de los límites reales del medio y del motor.
- Casetes: seleccionar una pista de audio predefinida.
- Importar audio: seleccionar un archivo local compatible.
- Efecto VHS: activar/desactivar los efectos en el sticker generado.
- Grabar cinta: renderizar y guardar el resultado; mostrar progreso y errores comprensibles.
- Videoteca: listar los resultados locales y permitir abrirlos/compartirlos.
- Enviar a WhatsApp: usar una ruta de exportación compatible y probada en el dispositivo.

## 6. Reglas de interfaz para botones

Estilo base acordado:

```css
button {
  font: 20px VT323, monospace;
  background: #3d3b47;
  color: #eee9dc;
  border: 0;
  border-bottom: 5px solid #15141a;
  border-radius: 6px;
  padding: 9px;
  cursor: pointer;
  text-align: center;
}

button:active {
  border-bottom-width: 1px;
}

button:disabled {
  opacity: .4;
}
```

En Flutter, reproducir esta sensación con widgets y estados equivalentes; no introducir CSS en la app nativa.

## 7. Criterios de aceptación iniciales

- La pantalla principal respeta el orden de bloques indicado.
- Toda la interfaz visible está en español.
- No aparece un tema claro ni colores de acento fuera de la paleta.
- El visor vacío muestra «SIN CINTA» dibujado en el canvas.
- Los sliders muestran su valor actualizado.
- Los estados de carga, grabación, éxito y error son visibles.
- El usuario puede volver a abrir un sticker guardado en la videoteca.
- El efecto VHS se refleja en el archivo generado cuando está activado.
- La exportación se prueba en Android real; no se asume compatibilidad universal de stickers con sonido.

## 8. Secuencia de implementación

1. Fijar idioma y tema oscuro.
2. Incorporar Caveat y VT323.
3. Crear la pantalla principal y sus componentes visuales.
4. Conectar importación de foto/video y previsualización.
5. Conectar trim de inicio/duración.
6. Conectar selección e importación de audio.
7. Implementar render VHS en el resultado exportado.
8. Integrar videoteca y exportación/compartición.
9. Ejecutar pruebas de compilación y pruebas manuales en Android.

## 9. Notas de mantenimiento

- Mantener el motor de renderizado y audio existente mientras cumpla los requisitos.
- No cambiar el identificador de paquete ni el nombre interno Dart sin una migración planificada.
- Mantener avisos de autoría y la licencia GPL-3.0 del proyecto base.
- La integración de envío de sonido basada en protocolo no oficial debe permanecer aislada y documentada como experimental.
