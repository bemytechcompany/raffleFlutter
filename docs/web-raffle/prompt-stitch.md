# Prompts para Google Stitch

Cómo usarlos (según la guía oficial de Stitch y lo que ha funcionado a otros usuarios):

- Usa el modo **Web** para la landing. El modo Mobile genera otra pantalla aparte (Prompt 4).
- Adjunta las capturas **en el mismo mensaje** del Prompt 1. La imagen da la estructura y el texto
  la intención; por eso el prompt dice qué hacer con cada imagen.
- Stitch rinde mejor con instrucciones concretas y cortas. Con prompts de más de unos 5.000
  caracteres omite componentes. Cada prompt de aquí está por debajo de eso.
- Después del primer resultado, **un cambio por prompt**. No mezcles cambios de distribución con
  cambios de componentes.
- Guarda una captura de cada versión que te guste: Stitch no siempre recuerda la anterior.

Imágenes para adjuntar (carpeta `capturas/`):

| Archivo | Dónde va |
|---|---|
| `00-icono-app.png` | Logo en la barra superior. |
| `01-lista-de-rifas.png` | Teléfono del hero. |
| `04-boleto-del-comprador.png` | Segundo teléfono del hero. |
| `05-poster-para-compartir.png` | Bloque "Comparte tu rifa". |
| `02-detalle-y-resumen.png`, `03-cuadricula-de-numeros.png`, `06-ayuda-y-tutoriales.png`, `07-crear-rifa-con-premio.png` | Opcionales, para galería o funciones. |

---

## Prompt 1 · Landing (modo Web)

```text
Landing page de escritorio para «Raffle - Rifas y Sorteos», app móvil gratuita (Android y iPhone) de BEMYTECH para organizar rifas desde el celular: crear la rifa con su premio, apartar y vender números, enviar a cada comprador su boleto por WhatsApp, compartir el póster de números disponibles, llevar las cuentas y elegir el ganador. Público: emprendedores, tiendas, colegios, fundaciones y grupos que hacen rifas en Colombia y Latinoamérica. Todo el texto en español, tuteando, frases cortas.

Estilo: moderno, cercano y confiable, tema oscuro como la app. Fondo negro #000000, tarjetas #1E1E1E con esquinas de 16 px, texto blanco y gris claro. Color principal verde menta #69F0AE: botones con texto negro y bordes totalmente redondeados. Acentos: dorado #FFC107 solo para el premio, morado #673AB7 solo junto al póster. Títulos en una sans-serif geométrica (Poppins o similar) y textos en Roboto. Mucho aire, sin degradados recargados ni ilustraciones genéricas.

Las imágenes adjuntas son capturas reales de la app: muéstralas tal cual dentro de marcos de teléfono, sin redibujarlas ni inventar pantallas. El ícono adjunto es el logo.

Secciones, de arriba hacia abajo:
1. Barra superior fija: a la izquierda el ícono y «Raffle»; al centro «Funciones», «Cómo funciona», «Tutoriales», «Preguntas»; a la derecha botón verde «Descargar gratis».
2. Hero en dos columnas. Izquierda: título grande «Organiza tus rifas desde el celular»; subtítulo «Aparta y vende números, envía el boleto con el premio por WhatsApp y lleva las cuentas claras. Gratis, sin registro y tus datos se quedan en tu teléfono.»; insignias oficiales de Google Play y App Store. Derecha: dos teléfonos superpuestos con la lista de rifas y el boleto del comprador.
3. Franja de confianza con 4 íconos pequeños: «Gratis», «Sin registro», «Funciona sin internet», «Tus datos no salen de tu teléfono».
4. Funciones: cuadrícula de 6 tarjetas con ícono de línea verde, título y una línea: «Rifas en minutos» (en la app o con la lotería, de 00 a 9999); «Aparta y vende» (varios números a un comprador de una vez); «Boleto con el premio» (imagen o texto listo para WhatsApp); «Póster de disponibles» (plantillas y colores); «Cuentas claras» (cobrado, apartado y pendiente); «Avisos a tiempo» (reservas sin pagar y sorteos cercanos).
5. Cómo funciona: 3 pasos numerados en fila: «Crea la rifa y ponle el premio», «Anota a cada comprador», «Comparte y elige al ganador».
6. Bloque alternado: a la izquierda el póster adjunto dentro de un teléfono; a la derecha el título «Comparte tu rifa en segundos» y 3 viñetas cortas.
7. Tutoriales: título «Aprende en un minuto», 3 tarjetas de video verticales tipo YouTube Shorts con título debajo y el enlace «Ver todos los tutoriales».
8. Preguntas frecuentes en acordeón, 5 preguntas.
9. Llamado final en una tarjeta verde menta con texto negro: «Tu próxima rifa, más fácil» y las insignias de las tiendas.
10. Pie de página: «Raffle es un producto de BEMYTECH», enlaces «Política de privacidad», «Términos y condiciones», «Soporte» y «Eliminar mis datos», correo contacto@bemytech.io y botón de WhatsApp.

No incluyas precios, testimonios ni cifras inventadas, pagos en línea, códigos QR de verificación ni formularios de registro.
```

---

## Prompt 2 · Plantilla de página legal (modo Web)

Úsala para Privacidad; luego pide "duplica esta pantalla" para Términos y Eliminar mis datos,
cambiando solo el título y la tarjeta de resumen.

```text
Página de texto legal del mismo sitio de Raffle, con la misma barra superior y el mismo pie de página de la landing. Fondo negro, columna de lectura centrada de 720 px, texto blanco en Roboto de 17 px con interlineado amplio, títulos de sección en verde menta #69F0AE.

Arriba: título «Política de privacidad» y debajo, en gris, «Raffle - Rifas y Sorteos · Última actualización: [fecha]». Luego una tarjeta de resumen #1E1E1E con 4 puntos y sus íconos: «Sin cuentas ni registro», «Sin publicidad de terceros ni rastreo», «Tus datos se guardan solo en tu teléfono», «Puedes borrarlo todo desde la app».

En escritorio, un índice fijo a la izquierda con las secciones numeradas; en móvil, el índice va arriba y se despliega. Secciones con títulos h2 y párrafos de relleno. Al final, una tarjeta de contacto con correo, WhatsApp y dirección. Sin imágenes decorativas.
```

---

## Prompt 3 · Soporte (modo Web)

```text
Página de soporte del mismo sitio de Raffle, con la misma barra superior y el mismo pie de página. Fondo negro, tarjetas #1E1E1E, botones verde menta #69F0AE con texto negro y bordes totalmente redondeados.

Arriba: título «¿Necesitas ayuda?» y el subtítulo «Escríbenos o mira los tutoriales: te respondemos por WhatsApp o correo.». Debajo, tres tarjetas grandes en fila: «WhatsApp» con el botón «Escribir por WhatsApp»; «Correo» con contacto@bemytech.io; «Tutoriales en video» con el botón «Ver tutoriales».

Después, preguntas frecuentes en acordeón con 8 preguntas, y al final un bloque «Datos de la empresa» con razón social, dirección en Pereira, Colombia, teléfono y correo.
```

---

## Prompt 4 · Versión móvil de la landing (modo Mobile)

```text
Versión móvil de 390 px de ancho de la landing de Raffle, con el mismo estilo oscuro y verde menta. Menú en hamburguesa, hero en una columna con un solo teléfono (la lista de rifas adjunta), funciones en tarjetas de una columna, pasos en vertical y un botón «Descargar gratis» fijo en la parte de abajo.
```

---

## Prompts cortos para corregir

Usa uno por mensaje:

- `En el hero, haz el título más grande y deja el subtítulo en dos líneas.`
- `Usa en los botones verde menta #69F0AE con texto negro y bordes totalmente redondeados.`
- `En Funciones, usa íconos de línea en verde menta y el mismo tamaño en todas las tarjetas.`
- `En el hero, reemplaza el teléfono derecho por la captura del boleto adjunta, sin modificarla.`
- `Quita cualquier texto en inglés y deja todo en español.`
- `Quita los testimonios y las cifras de usuarios.`
- `Haz que el premio del boleto se vea con el dorado #FFC107 en los textos que lo mencionan.`
