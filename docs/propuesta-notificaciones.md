# Notificaciones en Raffle — propuesta

Estado: propuesta para decidir; nada de esto está implementado todavía.

## Principios

- **Pocas y accionables.** Solo avisos que evitan perder plata o quedar mal con los compradores.
  Cada aviso dice qué rifa, qué pasa y qué hacer, y al tocarlo lleva justo ahí.
- **Todo en el teléfono.** La app no tiene servidor y los datos solo cambian cuando se usa, así
  que cada aviso se puede calcular y programar en el momento en que cambian los datos. Sin
  Firebase, sin cuentas, sin tareas en segundo plano: no gasta batería y la ficha de Play sigue
  diciendo «No se recopilan datos».
- **Permiso en el momento justo.** No al abrir la app por primera vez, sino al crear la primera
  rifa con fecha: «¿Te avisamos el día del sorteo?».
- **Accesibles.** Textos cortos con el nombre de la rifa y cifras concretas, que TalkBack lee
  completos; en la app, avisos con texto y no solo con color.

## Qué notificar

| # | Aviso | Cuándo | Dónde | Al tocarlo | ¿Hay datos hoy? |
|---|-------|--------|-------|-----------|-----------------|
| 1 | **Sorteo mañana**: «Mañana se juega «Rifa Moto». Quedan 37 números libres y 5 reservas sin pagar.» | Día anterior, a la hora elegida (9:00 por defecto) | Teléfono y app | Abre la rifa | Sí |
| 2 | **Sorteo hoy**: lotería → «Cuando salga el resultado, registra el número ganador»; app → «Ya puedes sortear el ganador» | Día del sorteo, a la hora elegida | Teléfono y app | Abre la rifa en el botón de ganador | Sí |
| 3 | **Sorteo vencido sin ganador**: «La rifa «Rifa TV» se jugó el 31 de diciembre y aún no tiene número ganador» | Al día siguiente y otra vez a los 3 días (máximo 2); en la app, mientras siga así | Teléfono y app | Abre «Registrar Número Ganador» | Sí |
| 4 | **Reservas sin pagar antes del sorteo**: «5 números reservados sin pagar en «Rifa Moto»» | 2 días antes y el día anterior (se une al aviso 1) | Teléfono y app | Abre la lista filtrada en «Reservados» | Sí el conteo; la antigüedad de cada reserva necesita la columna nueva `reserved_at` |
| 5 | **Sorteo entre participantes hoy**: «Hoy es el sorteo «Navidad»: 24 participantes» | Día del sorteo | Teléfono y app | Abre el sorteo | Sí (`giveaways.draw_date`, `status`) |
| 6 | **Papelera por vencer**: «La rifa «Rifa vieja» se borrará en 3 días» | 3 días antes de cumplir 30 en la papelera | Teléfono | Abre la papelera | Sí (`deleted_at`) |
| 7 | **Rifa agotada**: «¡Vendiste todos los números! Ya puedes sortear» | Al vender el último número | Solo en la app | — | Sí |
| 8 | **Rifa vencida que sigue activa**: «¿Marcar «Rifa TV» como finalizada?» | Mientras la fecha esté pasada y el estado siga activo | Solo en la app | Cambia el estado | Sí |
| 9 | **Nuevo tutorial**: punto en «Acerca de» cuando la lista de YouTube trae un video no visto | Al abrir la app con internet | Solo en la app | Abre el video | Falta guardar el último visto |

No recomiendo avisos genéricos («hace días no abres la app»), de marketing ni diarios: molestan, y
el usuario termina desactivando todas las notificaciones, incluidas las útiles.

## Cómo se vería en la app

- **Campana con contador** en la barra superior (junto a «Acerca de») que abre el **centro de
  avisos**: la lista de pendientes, cada uno con su botón de acción.
- **Banner en la lista de rifas**: «2 rifas esperan su número ganador · Ver».
- **Etiqueta en cada tarjeta**: «Sorteo hoy», «Sorteo mañana», «Vencida sin ganador»,
  «5 reservas sin pagar».
- **En el detalle de la rifa**: tarjeta destacada sobre la cuadrícula con el botón de ganador.

## Cómo implementarlo

1. **Un solo motor de reglas** (`lib/features/alerts/domain/alert_rules.dart`): una función pura
   `buildAlerts(ahora, rifas, sorteos, conteos, papelera, ajustes)` que devuelve `AppAlert`
   (id estable, tipo, rifa, título, texto, `fireAt`, prioridad). El banner, el centro de avisos
   y las notificaciones del teléfono salen de la misma lista, así nunca se contradicen.
2. **Datos**: los contadores por rifa ya salen de SQLite (`getRaffleSummaries`); se agrega el de
   reservas si falta y una consulta para la papelera por vencer.
3. **Programador** (`lib/features/alerts/data/notification_scheduler.dart`) con
   `flutter_local_notifications` + `timezone` + `flutter_timezone`:
   - `syncAll()` cancela lo programado y vuelve a programar los avisos futuros. Es idempotente y
     barato (decenas de rifas).
   - Se llama al abrir la app y después de cada cambio: crear, editar, borrar o restaurar una
     rifa o sorteo; vender, reservar o liberar; registrar ganador; cambiar estado.
   - IDs estables (`rifaId * 10 + tipo`) para reprogramar sin duplicar.
   - iOS admite 64 notificaciones pendientes: se programan solo las 60 más próximas.
   - Al tocar la notificación, el `payload` (`raffle:12`) abre el detalle con un `navigatorKey`
     global, también si la app estaba cerrada (`getNotificationAppLaunchDetails`).
4. **Android** (`minSdk 24`, `targetSdk 36`):
   - `POST_NOTIFICATIONS` en tiempo de ejecución (Android 13+), pedido en contexto.
   - `RECEIVE_BOOT_COMPLETED`: el plugin reprograma tras reiniciar el teléfono.
   - Programación **inexacta** (`AndroidScheduleMode.inexactAllowWhileIdle`): no necesita el
     permiso de alarmas exactas, que Play restringe; unos minutos de margen no importan para un
     recordatorio de las 9:00.
   - Canales separados («Sorteos», «Cobros», «Papelera») para que se silencien por tipo desde
     los ajustes de Android.
5. **iOS**: pedir permiso (alerta, sonido e insignia) y registrar el delegado en
   `AppDelegate.swift` para mostrarlas con la app abierta.
6. **Ajustes**: dar uso a `SettingsPage`, que existe pero hoy no se puede abrir: activar o
   desactivar cada tipo, hora del recordatorio y «avisarme un día antes». Guardarlos con
   `shared_preferences` (o una tabla `settings` en SQLite).
7. **Pruebas**: reglas con reloj fijo (unitarias), programador con un falso del plugin, widgets
   del banner y del centro de avisos, y prueba manual en el emulador adelantando la fecha.

## Fases

| Fase | Qué incluye | Permisos o dependencias nuevas | Tamaño aprox. |
|------|-------------|-------------------------------|---------------|
| **1** | Motor de reglas y avisos dentro de la app: campana, centro de avisos, banner y etiquetas (avisos 1–3, 5, 7, 8) | Ninguno | 1–2 días |
| **2** | Notificaciones del teléfono para sorteo mañana, hoy y vencido, y sorteos de participantes; permiso en contexto; toque que abre la rifa; ajustes | `flutter_local_notifications`, `timezone`, `flutter_timezone`, `shared_preferences`; `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED` | 2 días |
| **3** | Reservas con antigüedad (migración: `reserved_at` en `tickets`), papelera por vencer, nuevo tutorial | Migración de base de datos | 1–2 días |

Al terminar, agregar al checklist de videos el tutorial «Avisos y notificaciones».
