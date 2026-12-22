# Cinta Club — Brief de producto y experiencia

**Documento de preparación**  
**Plataforma inicial:** Android  
**Idioma:** español  
**Estado:** dirección visual y funcional acordada

## 1. Concepto

Cinta Club transforma fotos y videos en stickers con el encanto de una sala de estar de principios de los 2000: un reproductor VHS, un estéreo casetera y un rack de TV donde se guardan las cintas. No debe parecer un panel digital moderno disfrazado de retro; la interfaz debe sentirse como objetos físicos reinterpretados para una app móvil.

Microcopy de referencia:
- «Mete una cinta»
- «Rebobinando…»
- «Grabando cinta»
- «Cinta lista»
- «Sin casete»
- «Carga tu propio sonido»

## 2. Metáfora visual y estructura

La pantalla es una composición vertical de tres objetos relacionados:

1. **Etiqueta superior:** nombre Cinta Club como etiqueta adhesiva pegada a la carcasa.
2. **Reproductor VHS:** el visor de video debe parecer la pantalla frontal de una videograbadora/reproductor VHS de sobremesa. El video se ve dentro de una ventana con cristal oscuro, bisel grueso, pequeñas marcas de uso, indicador REC y detalles mecánicos discretos. La pantalla sigue siendo un canvas cuadrado lógico de 512 × 512.
3. **Estéreo casetera:** debajo del visor, la botonera principal debe parecer un equipo estéreo/casetera compacto. Botones físicos para importar video, importar foto, play/pausa, rebobinar y avanzar cuando corresponda. Los controles de inicio y duración deben parecer diales o deslizadores mecánicos, pero seguir siendo fáciles de tocar y leer.
4. **Audio del usuario:** no incluir pistas, efectos ni sonidos preinstalados. La app comienza sin casetes de sonido. El usuario importa sus propios archivos de audio desde el dispositivo. Mostrar un estado vacío atractivo, por ejemplo «SIN CASete» / «Carga tu propio sonido», y una acción clara «🎙 Cargar sonido». Tras importar, mostrar el nombre del archivo y controles para escucharlo, reemplazarlo o quitarlo.
5. **Grabación:** el botón «● Grabar cinta» debe sentirse como el botón físico principal del equipo, con confirmación visual y estado de grabación.
6. **Rack de TV / videoteca:** la videoteca ocupa la zona inferior y debe parecer la parte baja de un mueble rack de televisión de los años 2000. Las cintas guardadas se muestran como pequeños casetes VHS en estantes o compartimentos. Cada uno puede tener una etiqueta con título, fecha o duración. La colección debe poder desplazarse verticalmente sin perder accesibilidad.
7. **Compartir:** «Enviar a WhatsApp» aparece integrado en la zona de la videoteca o al abrir una cinta guardada, sin competir visualmente con el botón de grabación.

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

No agregar otros colores de acento. Los materiales pueden usar variaciones de luz/sombra derivadas de los mismos tonos, sin introducir nuevos colores.

### Tipografía

- Título principal: Lobster, 34 px, estilo manuscrito/display.
- Resto de interfaz: Roboto Mono, 20 px, monospace.
- Indicador REC: Roboto Mono, 24 px.
- Usar las fuentes locales ya incluidas en `assets/fonts` para que la app funcione sin conexión.
- Texto overlay del canvas: monospace, 38 px.

### Layout

- Mobile-first, una columna.
- Ancho máximo de contenido: 420 px.
- Padding horizontal: 12 px.
- Respetar safe areas del dispositivo.
- Tema exclusivamente oscuro.
- Mantener una jerarquía clara: reproductor primero, estéreo casetera después, rack/videoteca abajo.

## 4. Reproductor VHS

- Marco inspirado en un VCR de sobremesa: bisel ancho, esquinas redondeadas y una pequeña línea de separación entre carcasa y pantalla.
- Ventana de imagen con borde oscuro de 10 px, radio 18 px y fondo negro.
- Canvas lógico: 512 × 512; adaptado al ancho disponible.
- Scanlines sutiles superpuestas, sin capturar eventos de puntero.
- Indicador REC arriba a la izquierda, rojo, con sombra negra.
- Detalles físicos discretos: tornillos sugeridos, ranura de cinta, pequeña ventana/LED y marcas de uso. No saturar ni tapar la imagen.
- Estado vacío: pintar directamente en canvas el fondo `#1b2a8f` y el texto blanco «SIN CINTA».
- Efecto opcional de imagen: bandas oscuras semitransparentes cada 8 px, timestamp naranja «22 DIC 1996» abajo a la derecha y «● REC» rojo arriba a la izquierda.
- El efecto VHS exportado solo se aplica si el usuario lo activa; el overlay de previsualización no debe confundirse con el render final.

## 5. Estéreo casetera y controles

La botonera debe leerse visualmente como un estéreo casetera de los años 90/2000, no como una cuadrícula genérica de botones de app.

- Botones físicos diferenciados para `VIDEO`, `FOTO`, `PLAY/PAUSA`, `REW` y `FF` cuando la acción sea aplicable.
- Botones con relieve, bisel inferior y respuesta táctil clara.
- Inicio y duración con escala visible y valor numérico en vivo. La estética puede recordar a potenciómetros o controles deslizantes del equipo, pero el área táctil debe ser amplia.
- Evitar controles decorativos que parezcan interactivos si no realizan una acción.
- No sacrificar contraste, legibilidad ni accesibilidad por el realismo.

## 6. Audio: solo archivos del usuario

- No empaquetar música, efectos, loops, samples ni casetes de demostración preinstalados.
- El estado inicial de audio es vacío.
- Acción principal: «🎙 Cargar sonido».
- Permitir importar formatos admitidos por el motor existente y mostrar errores claros para formatos no compatibles.
- Tras cargar: mostrar nombre de archivo, duración y controles de reproducir/pausar, reemplazar y quitar.
- Mantener el recorte de audio y la sincronización con el video cuando el motor lo permita.
- No crear una biblioteca de sonidos incluida con la app. La videoteca contiene las creaciones del usuario, no una colección de audio de fábrica.

## 7. Rack de TV y videoteca

- La zona inferior evoca el mueble rack bajo una televisión CRT de principios de los 2000.
- Usar compartimentos/estantes horizontales con profundidad visual sutil, cantos, pequeñas sombras y separadores.
- Las creaciones se representan como cintas VHS en miniatura, con etiqueta legible.
- Variar ligeramente la inclinación de algunas cintas y la posición de las etiquetas para dar naturalidad; no variar el tamaño de las áreas táctiles.
- Estados: videoteca vacía con invitación a grabar la primera cinta; videoteca con cintas; carga/progreso; error de lectura.
- Cada cinta debe poder seleccionarse y abrir una vista de detalle con previsualización, fecha/duración si existe y acciones disponibles.
- La colección debe ser usable con scroll y con lectores de pantalla.

## 8. Imperfecciones humanas: reglas de acabado

El diseño debe sentirse usado, querido y real, no perfectamente simétrico ni generado en serie. Introducir pequeñas imperfecciones deliberadas:

- Etiquetas adhesivas con rotación leve y variable, nunca más de unos pocos grados.
- Tornillos, marcas de roce, polvo muy sutil, líneas de molde y pequeñas diferencias de alineación entre piezas.
- Algún botón puede quedar uno o dos píxeles desfasado respecto a la retícula, siempre que no afecte su área interactiva.
- Bordes con desgaste mínimo y sombras no totalmente uniformes.
- Cintas del rack con inclinaciones discretas y etiquetas escritas/pegadas con pequeñas variaciones.
- Pequeñas diferencias de espaciado visual para evitar una simetría excesivamente clínica.

**Límites obligatorios:**
- La imperfección solo afecta a la capa visual, nunca al layout funcional ni al hitbox.
- No rotar ni deformar el texto de controles hasta dificultar su lectura.
- No mover componentes interactivos fuera de su retícula de accesibilidad.
- Mantener tamaños táctiles cómodos, contraste suficiente, foco visible y comportamiento predecible.
- No añadir ruido, grano ni desgaste sobre el contenido original del usuario salvo que active el efecto VHS exportable.

## 9. Comportamiento y textos

- Video: elegir un archivo de video compatible y mostrarlo en el reproductor VHS.
- Foto: elegir una imagen y mostrarla en el visor.
- Play/Pausa: reproducir o pausar la previsualización.
- REW/FF: desplazar la posición de reproducción en incrementos claros, si el medio lo permite.
- Inicio: ajustar el punto inicial del fragmento.
- Duración: ajustar la duración dentro de los límites reales del medio y del motor.
- Cargar sonido: elegir un archivo local del usuario; no ofrecer sonidos de fábrica.
- Efecto VHS: activar/desactivar los efectos en el sticker generado.
- Grabar cinta: renderizar y guardar el resultado; mostrar progreso y errores comprensibles.
- Videoteca: listar resultados locales como cintas en el rack.
- Enviar a WhatsApp: usar una ruta de exportación compatible y probada en el dispositivo.

## 10. Criterios de aceptación iniciales

- La pantalla se reconoce como reproductor VHS + estéreo casetera + rack de TV, no como una app genérica con skin retro.
- Toda la interfaz visible está en español.
- Solo existe tema oscuro y se respeta la paleta aprobada.
- El visor vacío muestra «SIN CINTA» dibujado en el canvas.
- No hay pistas, efectos ni sonidos preinstalados.
- El usuario puede importar, escuchar, reemplazar y quitar su propio audio.
- Los controles de estéreo son funcionales y accesibles.
- La videoteca se percibe como la parte inferior del rack de TV y permite abrir cintas.
- Las imperfecciones visuales no afectan hitboxes, alineación funcional, legibilidad ni accesibilidad.
- Los sliders muestran valores actualizados.
- Los estados de carga, grabación, éxito y error son visibles.
- El efecto VHS se refleja en el archivo generado cuando está activado.
- La exportación se prueba en Android real; no se asume compatibilidad universal de stickers con sonido.

## 11. Secuencia de implementación

1. Fijar idioma y tema oscuro.
2. Incorporar Caveat y VT323.
3. Crear el reproductor VHS como componente visual y canvas.
4. Crear la botonera de estéreo casetera y conectar importación/controles.
5. Eliminar cualquier selector o preset de audio preinstalado; implementar estado vacío y carga de audio local.
6. Conectar trim de inicio/duración y sincronización.
7. Implementar render VHS en el resultado exportado.
8. Crear el rack inferior y la videoteca de cintas guardadas.
9. Integrar exportación/compartición.
10. Ejecutar pruebas de compilación y pruebas manuales en Android.

## 12. Notas de mantenimiento

- Mantener el motor de renderizado y audio existente mientras cumpla los requisitos.
- No cambiar el identificador de paquete ni el nombre interno Dart sin una migración planificada.
- Mantener avisos de autoría y la licencia GPL-3.0 del proyecto base.
- La integración de envío de sonido basada en protocolo no oficial debe permanecer aislada y documentada como experimental.
