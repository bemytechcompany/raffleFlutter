import 'package:equatable/equatable.dart';

/// Cuántos boletos hay en cada estado.
///
/// Lo calcula SQLite con un `GROUP BY`. Existe para que ni el listado ni el
/// detalle tengan que cargar los boletos solo para contarlos: una rifa de
/// lotería de cuatro dígitos son diez mil filas.
class TicketCounts extends Equatable {
  final int available;
  final int reserved;
  final int sold;

  /// Lo que suman los vendidos, cada uno al precio al que se vendió, en
  /// unidades mínimas.
  ///
  /// Lo suma la base y no sale de `sold × precio`: si la rifa cambia de
  /// precio, lo ya cobrado no puede cambiar con él.
  final int soldMinor;

  /// Lo mismo para los apartados: lo comprometido sin cobrar.
  final int reservedMinor;

  const TicketCounts({
    this.available = 0,
    this.reserved = 0,
    this.sold = 0,
    this.soldMinor = 0,
    this.reservedMinor = 0,
  });

  static const TicketCounts empty = TicketCounts();

  factory TicketCounts.fromMap(Map<String, int> counts) {
    return TicketCounts(
      available: counts['available'] ?? 0,
      reserved: counts['reserved'] ?? 0,
      sold: counts['sold'] ?? 0,
      soldMinor: counts['sold_minor'] ?? 0,
      reservedMinor: counts['reserved_minor'] ?? 0,
    );
  }

  int get total => available + reserved + sold;

  /// Proporciones entre 0 y 1. Con cero boletos devuelven 0, nunca `NaN`:
  /// un `NaN` acabaría en un `Expanded(flex:)` y reventaría la pantalla.
  double get soldRatio => _ratio(sold);
  double get reservedRatio => _ratio(reserved);
  double get availableRatio => _ratio(available);

  /// Parte ya comprometida: vendido más reservado.
  double get committedRatio => _ratio(sold + reserved);

  double _ratio(int value) => total == 0 ? 0 : value / total;

  /// Lo que falta por vender, en unidades mínimas. Los disponibles sí se
  /// venderán al precio actual, así que este es el único importe que lo usa.
  int remainingMinor(int priceMinor) => available * priceMinor;

  /// Meta de ventas: lo cobrado, lo apartado y lo que falta, cada parte a su
  /// precio. Con `precio × total` la meta dejaba de cuadrar con las tres
  /// cifras del resumen en cuanto cambiaba el precio.
  int goalMinor(int priceMinor) =>
      soldMinor + reservedMinor + remainingMinor(priceMinor);

  @override
  List<Object?> get props =>
      [available, reserved, sold, soldMinor, reservedMinor];
}

/// Los boletos vendidos o apartados de una rifa y a qué precio quedaron.
///
/// Lo consulta la edición de la rifa antes de cambiar el precio, para
/// preguntar qué hacer con ellos.
class CommittedPrices extends Equatable {
  final int count;

  /// Precio más bajo y más alto entre ellos; `null` si no hay ninguno.
  final int? minPriceMinor;
  final int? maxPriceMinor;

  const CommittedPrices({
    this.count = 0,
    this.minPriceMinor,
    this.maxPriceMinor,
  });

  static const CommittedPrices none = CommittedPrices();

  /// El precio de todos si es el mismo; `null` si quedaron a precios
  /// distintos o no hay ninguno.
  int? get uniformPriceMinor =>
      count > 0 && minPriceMinor == maxPriceMinor ? minPriceMinor : null;

  /// Hay alguno a un precio distinto de [priceMinor]. Si no, cambiar la
  /// rifa a ese precio no les afecta y no hace falta preguntar nada.
  bool anyPricedOtherThan(int priceMinor) =>
      count > 0 && uniformPriceMinor != priceMinor;

  @override
  List<Object?> get props => [count, minPriceMinor, maxPriceMinor];
}

/// Cuántos boletos tienen comprador asignado en una rifa.
class BuyerCounts extends Equatable {
  final int total;
  final int sold;
  final int reserved;

  const BuyerCounts({
    this.total = 0,
    this.sold = 0,
    this.reserved = 0,
  });

  static const BuyerCounts empty = BuyerCounts();

  @override
  List<Object?> get props => [total, sold, reserved];
}
