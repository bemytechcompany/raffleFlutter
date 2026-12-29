import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:raffle/core/l10n/l10n.dart';
import '../bloc/participant_bloc.dart';

class GiveawayStatsWidget extends StatelessWidget {
  final int giveawayId;

  const GiveawayStatsWidget({super.key, required this.giveawayId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ParticipantBloc, ParticipantState>(
      builder: (context, state) {
        if (state is ParticipantLoaded) {
          final total = state.participants.length;
          // Solo los que siguen en el bombo. Contando `isPreselected` a secas,
          // el número se quedaba clavado en el inicial: los ya premiados
          // seguían sumando aunque no pudieran volver a salir.
          final preselected =
              state.participants.where((p) => p.isPendingPreselection).length;
          final winners = state.participants.where((p) => p.isWinner).length;

          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatCard(context.l10n.giveawayStatParticipants, total),
              _buildStatCard(context.l10n.giveawayStatPreselected, preselected),
              _buildStatCard(context.l10n.giveawayStatWinners, winners),
            ],
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildStatCard(String title, int value) {
    // Un tercio del ancho como mucho: con la letra grande las tres juntas no
    // caben, y el título se encoge en vez de salirse.
    return Flexible(
      child: Card(
        color: Colors.grey[850],
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text(
                value.toString(),
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  title,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
