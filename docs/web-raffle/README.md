# Sitio web de Raffle

Guía para armar la web de Raffle (landing + páginas legales) con Google Stitch y publicarla
en Castevo. Los textos son específicos de la app y salen de revisar su código.

Archivos de esta carpeta:

| Archivo | Para qué |
|---|---|
| `prompt-stitch.md` | Los prompts para Stitch, en el orden en que se usan. |
| `textos-del-sitio.md` | El texto final de cada página: landing, privacidad, términos, soporte y eliminar datos. |
| `capturas/` | Capturas reales de la app (datos de demostración), el ícono y el logo de BEMYTECH. |
| `media/` | Tres clips en bucle, sin audio, grabados en la app actual (MP4 de 350–570 KB) con su imagen de portada: `hero-boleto` (abrir la rifa y enviar el boleto con el premio), `vender-varios` (vender 3 números de una vez) y `poster-plantillas` (cambiar la plantilla del póster). |
| `sitio/index.html` | La landing visual ya armada con los clips, las capturas y las miniaturas reales de los tutoriales de YouTube. Sirve de base para montarla en Castevo. |

Para verla en tu computador: `python -m http.server 8765 --directory docs/web-raffle` y abre
`http://localhost:8765/sitio/index.html`. Si se abre el archivo con doble clic, puede que no carguen los
videos.

## 1. Qué páginas hacen falta y por qué

| Página | URL sugerida | Lo pide | Obligatoria |
|---|---|---|---|
| Landing | `/raffle` | Nadie: es la cara de la app y el "sitio web" de la ficha. | No, pero suma confianza. |
| Política de privacidad | `/raffle/privacidad` | Google Play (Contenido de la aplicación) y App Store Connect (*Privacy Policy URL*). | **Sí, en las dos tiendas.** |
| Términos y condiciones | `/raffle/terminos` | Google Play, en la declaración de estado de comerciante (campo opcional). | No, pero conviene. |
| Soporte | `/raffle/soporte` | App Store Connect (*Support URL*, debe llevar datos de contacto reales). Play pide un correo de contacto. | **Sí para App Store.** |
| Eliminar mis datos | `/raffle/eliminar-datos` | Play solo la exige a apps con cuentas; Raffle no tiene. | No. Se incluye porque responde una duda frecuente. |

Requisitos que deben cumplir las páginas legales (Google Play):

- Página web pública y activa, con HTTPS, sin inicio de sesión ni bloqueo por país.
- Página web normal: **no PDF** ni archivo descargable, y no editable.
- Titulada claramente como "Política de privacidad".
- Debe nombrar la app (**Raffle - Rifas y Sorteos**) y la empresa (**BEMYTECH**) y explicar **todo** lo
  que la app hace con datos, aunque no recoja ninguno.
- Los términos deben aplicarse **a la app**, no solo al sitio web.

`bemytech.io/privacy-policy` y `bemytech.io/terms` hablan del sitio web, no de la app, y Play Console
tenía como privacidad de Raffle `https://bemytech.io` (la portada). Por eso se hicieron estas páginas
nuevas (ver la sección 4).

## 2. Cómo hacer el diseño en Stitch

**Ya generado:** proyecto «Raffle App Landing Page» en la cuenta de BEMYTECH,
`https://stitch.google.com/projects/2013877348147408525`. Tiene el sistema de diseño, la landing, las cuatro
páginas (privacidad, términos, soporte y eliminar mis datos) y sus versiones móviles. Los párrafos de
las páginas legales son **texto de relleno de Stitch**, con datos inexactos: al montar la web hay que
reemplazarlos por los de `textos-del-sitio.md`. Los teléfonos de la landing son recreaciones de la app;
si quieres, cámbialos por las capturas de `capturas/`.

Para repetirlo desde cero:

1. Entra a [stitch.withgoogle.com](https://stitch.withgoogle.com) y crea un proyecto en modo **Web**.
2. Adjunta con el clip estas imágenes de `capturas/` **antes** de enviar el primer prompt:
   `00-icono-app.png`, `01-lista-de-rifas.png`, `04-boleto-del-comprador.png` y `05-poster-para-compartir.png`.
3. Pega el **Prompt 1** de `prompt-stitch.md` (la landing).
4. Corrige con prompts cortos, **un cambio por prompt** (hay ejemplos al final de `prompt-stitch.md`).
   Guarda una captura cada vez que algo quede bien: Stitch a veces rehace la pantalla.
5. Con la landing lista, usa los Prompts 2 a 4 para la página legal, la de soporte y la versión móvil.
6. Exporta (código HTML o copia a Figma) y arma las páginas en Castevo.
7. Reemplaza los textos de relleno por los de `textos-del-sitio.md`.

Las capturas son del emulador con datos de demostración (nombres inventados) y la barra de estado
limpia. Si prefieres otras, cualquier pantalla de la app sirve igual.

## 3. Qué no decir en la web

Play ya rechazó una actualización por anunciar algo que la app no hace ("verificación rápida con QR").
La landing y la ficha deben decir solo lo que la app hace hoy. Evita:

- "Vende boletos en línea", "cobra en línea" o "pagos": la app no procesa pagos ni vende por internet.
  Lo correcto es "registra ventas y pagos".
- "Verificación con QR" o "boletos imposibles de falsificar".
- "Sorteos certificados" o "100 % legal": la legalidad depende de cada organizador y de su país.
- "Copia en la nube": la app no tiene nube propia.

## 4. Después de publicar las páginas

El sitio quedó publicado en `https://raffle.bemytech.io/` (plantilla de Castevo), con `/privacidad`,
`/terminos`, `/soporte` y `/eliminar-datos`.

Hecho el 20 dic 2026, junto con la versión 1.0.9 (11):

- **Play Console** › Contenido de la aplicación › Política de privacidad:
  `https://raffle.bemytech.io/privacidad`.
- **Play Console** › Estado de comerciante de la app: "Sí", con `https://raffle.bemytech.io/terminos`.
- **Play Console** › Configuración de la tienda › Sitio web: `https://raffle.bemytech.io/`.
- **Play Console** › Anuncios: "Sí, contiene anuncios", por el banner de Castevo dentro de la app.
- **En la app** (`about_page.dart`): "Acerca de Raffle" abre `/privacidad`, `/terminos` y la landing.

Pendiente:

- **App Store Connect**: *Privacy Policy URL* (`/privacidad`) y *Support URL* (`/soporte`).
- Si algún día la app agrega cuentas, analítica, anuncios de terceros o servidores propios, hay que
  actualizar la política de privacidad **antes** de publicar esa versión.

Los textos legales son una base sólida, pero conviene que un abogado los revise antes de publicarlos,
sobre todo la parte de rifas (Ley 643 de 2001 en Colombia).
