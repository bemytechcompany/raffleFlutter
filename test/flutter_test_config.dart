import 'dart:async';

import 'package:intl/date_symbol_data_local.dart';

/// Flutter ejecuta esto antes de cada archivo de pruebas.
///
/// En la app los nombres de los meses los carga `MaterialApp`; las pruebas sin
/// widgets que formatean fechas los necesitan cargados de antes.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  await initializeDateFormatting();
  await testMain();
}
