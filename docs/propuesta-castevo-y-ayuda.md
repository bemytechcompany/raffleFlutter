# Castevo en Raffle y pantalla de Ayuda — propuesta

Estado: propuesta para decidir; nada está implementado. Assets y boceto en `docs/promo-castevo/`.

## En resumen

- **Sí a promocionar Castevo.** Quien organiza rifas suele tener un negocio o emprender: es el público
  de Castevo. Raffle ya tiene usuarios activos; es publicidad propia y gratis.
- **Tres ajustes a la idea** para que no estorbe:
  1. Un **solo banner** con el mensaje completo, en vez de un carrusel que parte la frase en tres.
  2. **Debajo de la búsqueda y los filtros**, no arriba de todo.
  3. **Con medida**: uno a la vez, no a usuarios nuevos y, al cerrarlo, no vuelve en 30 días.
- **Videos: sí, a una pantalla de Ayuda, pero sin un cuarto ícono.** El ícono «i» pasa a ser «?»
  (Ayuda) y adentro van los tutoriales, el soporte, Castevo y «Acerca de».

## Barra superior: tres íconos, no cuatro

Hoy: título + campana (Avisos) + engranaje (Ajustes) + «i» (Acerca de). Un cuarto ícono en un teléfono
pequeño aprieta el título y deja botones muy juntos, difíciles de tocar y lentos de recorrer con TalkBack.

| Hoy | Propuesta |
|-----|-----------|
| Campana · Avisos | Campana · Avisos |
| Engranaje · Ajustes | Engranaje · Ajustes |
| «i» · Acerca de | **«?» · Ayuda** |

**Pantalla Ayuda**, en este orden (de lo más usado a lo menos):

1. **Tutoriales en video** — la lista de YouTube que hoy está en «Acerca de».
2. **¿Necesitas ayuda? Escríbenos por WhatsApp** — soporte BEMYTECH (falta el número).
3. **Otros productos de BEMYTECH** — tarjeta de Castevo (`tarjeta-otros-productos.png`).
4. **Acerca de Raffle** — versión, privacidad, términos y bemytech.io.

Extra que ayuda más que una lista: **ayuda en el momento justo**. En «No hay rifas creadas», un enlace
«Ver cómo crear una rifa (1 min)» que abre ese video; en «No hay sorteos todavía», el de sorteos.

## El banner

**Por qué no un carrusel 1-2-3**

- La mayoría ve solo el primer slide: «Gestiona todo tu negocio» sin el nombre Castevo (slide 2) ni
  BEMYTECH (slide 3) no lleva a ningún lado.
- Un carrusel que se mueve solo distrae de las rifas, y con TalkBack es difícil de usar (las guías de
  accesibilidad piden poder pausarlo).
- Ocupa la misma altura que un banner fijo, con menos mensaje visible.

**Recomendado:** `banner-castevo-recomendado.png` — «Gestiona todo tu negocio · con castevo.com · Un
producto de BEMYTECH · Conocer · X». Si de todos modos prefieres carrusel, los tres slides
(`banner-castevo-carrusel-1..3.png`) son completos por sí solos (cada uno lleva el símbolo, su mensaje
y el botón), y solo deberían cambiar al deslizar, nunca solos con TalkBack activo.

**Reglas para que no estorbe**

- **Dónde:** en Rifas, debajo de la búsqueda y los filtros; en Sorteos, encima de la lista. Nunca en
  el detalle de una rifa, en la cuadrícula ni al compartir.
- **Uno a la vez:** si está el aviso de rifas vencidas, ese va primero y Castevo no aparece.
- **No a usuarios nuevos:** solo cuando ya tienen al menos una rifa o sorteo, desde la segunda sesión.
- **Cerrar fácil:** X con área de 48 dp; al cerrarlo no vuelve en 30 días (se guarda en el teléfono).
- **«Conocer»** abre castevo.com en el navegador, con UTM para medir clics sin SDK ni cambios en la
  ficha de privacidad: `https://castevo.com/?utm_source=raffle_app&utm_medium=banner&utm_campaign=castevo`.
- **TalkBack:** «Publicidad de BEMYTECH. Castevo: gestiona todo tu negocio. Botón Conocer. Botón Cerrar».
- **Opcional:** encenderlo, apagarlo o cambiar el texto desde un JSON en bemytech.io, sin publicar
  versión (como ya se hace con la lista de YouTube).

**Tiendas**

- Google Play pregunta en Play Console si la app «contiene anuncios»; la promoción de un producto propio
  puede contar. Hay que revisarlo antes de publicar: si aplica, la ficha muestra «Contiene anuncios».
- App Store permite promocionar productos propios; no cambia nada.

## Assets (`docs/promo-castevo/`)

| Archivo | Para qué |
|---------|----------|
| `banner-castevo-recomendado.png` | Banner único recomendado (360 × 120 dp, a 3x) |
| `banner-castevo-carrusel-1..3.png` | Versión carrusel, slides completos |
| `tarjeta-otros-productos.png` | Tarjeta de Castevo para la pantalla de Ayuda |
| `castevo-simbolo-blanco.png` | Símbolo de cubos en blanco, fondo transparente |
| `boceto-lista-rifas.png` | El banner en la lista de Rifas |

- Color: morado Castevo `#7E31EB`; tipografía Poppins (ya está en el proyecto).
- **Falta el logo en SVG o PNG de 1024 px o más**: los que llegaron son de 200 px y sirven para bocetos.
- En la app, el banner se arma con **texto real + el símbolo**, no como una imagen: se ve nítido en
  cualquier pantalla, TalkBack lo lee y el texto se puede cambiar sin rediseñar.

## Cómo se implementaría

- Pantalla de Ayuda, mover los tutoriales, tarjeta de Castevo y cambio del ícono: medio día.
- Banner con sus reglas (prioridad de avisos, 30 días al cerrar, usuarios nuevos, UTM): medio día.
- Con pruebas y revisión en el emulador: alrededor de 1 día.
