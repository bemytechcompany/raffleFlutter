import 'package:flutter/material.dart';
import 'package:raffle/core/l10n/l10n.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(context.l10n.historyEmpty),
    );
  }
}
