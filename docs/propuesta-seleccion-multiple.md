# Varios números para un comprador — propuesta

Estado: propuesta para decidir; nada de esto está implementado todavía.

## El problema

Un usuario pregunta si puede venderle varios números a la misma persona y mandarle **un solo
boleto** con todos. Hoy no se puede:

- Cada número se toca, se marca y se le escribe el nombre y el contacto **uno por uno**.
- El boleto que se comparte es una imagen de **un solo número**: quien compra 5 recibe 5 imágenes.
- No hay forma de liberar o marcar como pagados varios números a la vez.

## La idea, sin que la vista se vuelva un caos

La pantalla normal **no cambia**: tocar un número sigue abriendo su ficha. Todo lo nuevo vive en un
**modo selección** aparte, como en la galería de fotos del teléfono, que se abre a propósito y se
cierra con la X o con el botón atrás.

1. **Cómo se entra**
   - Mantener presionado un número, o
   - el botón **«Seleccionar varios»** sobre la cuadrícula: más fácil de descubrir y la forma natural
     con TalkBack.
2. **Mientras está activo**
   - Tocar un número lo marca o lo desmarca: borde grueso y un ✓ sobre la celda (no solo color).
   - Arriba, el título cambia a **«3 seleccionados»** con una X para salir.
   - Abajo aparece **una sola barra fija** con los números elegidos en resumen (`05, 12, 40–45`) y
     como mucho 2–3 acciones. No hay botones dentro de las celdas ni menús flotantes.
   - La selección se conserva al cambiar de página de la cuadrícula.
   - **«Agregar por número»**: escribir `5, 12, 40-45` selecciona esos números sin buscarlos en la
     cuadrícula. Es clave en rifas grandes y para quien usa TalkBack.
3. **Acciones que dependen de lo seleccionado** (la barra solo muestra las que tienen sentido)

   | Lo seleccionado | Acciones en la barra |
   |-----------------|----------------------|
   | Todos disponibles | **Asignar a comprador** (reservar o vender) |
   | Todos de la misma persona | **Enviar boleto**, **Marcar pagados**, Liberar |
   | Mezcla | Asignar a comprador (avisa cuáles ya son de otra persona) y Liberar |

4. **«Asignar a comprador»** abre el mismo formulario de siempre: estado (Reservado/Vendido), nombre
   y contacto, más el total a cobrar (`3 números × $10.000 = $30.000`). Al guardar:
   - Se guardan todos juntos (todo o nada).
   - Si algún número ya era de otra persona, primero pregunta: «12 es de Ana y 47 de Luis.
     ¿Reemplazarlos?».
   - Aparece «3 números vendidos a Pedro · **Deshacer**» y, en el mismo aviso, **Enviar boleto**.
5. **Liberar varios** siempre pide confirmación, porque borra el nombre y el contacto de esos
   números, y también se puede deshacer.

## Un boleto con varios números

- Mismo diseño del boleto actual, pero con el nombre del comprador y **todos sus números** en
  pastillas (`05` `12` `47`), el estado de cada uno (pagado o reservado) y el total pagado y
  pendiente.
- Si son muchos, se agrupan en rangos (`40–45`) y la letra se ajusta para que quepa en una imagen.
- Opción **«Enviar como texto»** para WhatsApp: más liviano y lo lee TalkBack.
- El QR del boleto: conviene revisar qué promete. La ficha de Play ya tuvo un rechazo por anunciar
  «verificación rápida con QR».

## «Los números de este comprador»

Para que también sirva con ventas ya hechas: al abrir un número vendido, la ficha muestra
«Pedro tiene 3 números: 05, 12, 47» con **Enviar boleto con los 3** y **Seleccionarlos**.

- Se agrupa por contacto (o por nombre si no hay contacto), sin tabla nueva de compradores.
- Al escribir el nombre, la app **sugiere compradores anteriores** de la misma rifa, para que no
  queden «Pedro» y «pedro » como dos personas distintas.

## Cómo se implementa

- **Datos**: `updateTickets(ids, estado, nombre, contacto)` en una sola transacción, con la misma
  regla de `reserved_at` que `updateTicket`; `getTicketsByBuyer(raffleId, contacto|nombre)`.
  Sin migración.
- **Bloc**: evento `EditTickets` (varios) y `RestoreTickets` (deshacer); la selección es estado de la
  pantalla (`Set<int>` de números) y no se guarda.
- **Pantalla**: `TicketGrid` recibe `selectionMode`/`selected`/`onToggle`; una `SelectionBar`
  inferior; un `BuyerTicketsCard` que generaliza `TicketExportWidget` de 1 a N números.
- **Accesibilidad**: celdas con `Semantics(selected:)` («Número 12, disponible, seleccionado»), la
  barra anuncia el conteo (`liveRegion`), y todo se puede hacer sin mantener presionado.
- **Bloqueos**: sin modo selección si la rifa ya tiene ganador o está bloqueada.
- **Pruebas**: datos (transacción, `reserved_at`, deshacer), bloc, y widgets de modo selección,
  barra, conflicto y boleto con N números.

## Fases

| Fase | Qué incluye | Tamaño aprox. |
|------|-------------|---------------|
| **1** | Modo selección, asignar a comprador, liberar, deshacer y boleto con varios números | 2 días |
| **2** | «Agregar por número», números de este comprador en la ficha, sugerencias de compradores, marcar pagados | 1 día |

Al terminar, agregar al checklist de videos: «Vender varios números a un comprador».
