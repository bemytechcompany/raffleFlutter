import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Un encabezado fijo y, debajo, un cuerpo que ocupa el resto de la pantalla.
///
/// Es una `Column` con un `Expanded`, salvo cuando no cabe: con el teclado
/// abierto, la letra grande o un texto largo, el `Expanded` se queda sin
/// espacio y la columna se desborda. Aquí el cuerpo conserva
/// [minBodyHeight] y lo que sobra se desplaza.
class FillOrScroll extends StatelessWidget {
  final List<Widget> header;
  final Widget body;
  final double minBodyHeight;

  const FillOrScroll({
    super.key,
    required this.header,
    required this.body,
    this.minBodyHeight = 160,
  });

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      // La lista del cuerpo sigue siendo la principal de la pantalla.
      primary: false,
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: header,
          ),
        ),
        SliverLayoutBuilder(
          builder: (context, constraints) => SliverToBoxAdapter(
            child: SizedBox(
              height: math.max(
                constraints.viewportMainAxisExtent -
                    constraints.precedingScrollExtent,
                minBodyHeight,
              ),
              child: body,
            ),
          ),
        ),
      ],
    );
  }
}
