import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:raffle/core/l10n/app_error.dart';
import '../../domain/entities/participant.dart';
import '../../domain/use_cases/participant_usecases.dart';

part 'participant_event.dart';
part 'participant_state.dart';

class ParticipantBloc extends Bloc<ParticipantEvent, ParticipantState> {
  final ParticipantUseCases useCases;

  ParticipantBloc(this.useCases) : super(ParticipantInitial()) {
    on<LoadParticipants>(_onLoadParticipants);
    on<AddParticipantEvent>(_onAddParticipant);
    on<UpdateParticipantEvent>(_onUpdateParticipant);
    on<DeleteParticipantEvent>(_onDeleteParticipant);
    on<DeleteParticipantsByGiveawayEvent>(_onDeleteParticipantsByGiveaway);
    on<PreselectParticipantsEvent>(_onPreselectParticipants);
    on<DrawWinnerEvent>(_onDrawWinner);
    on<ResetGiveawayDrawEvent>(_onResetDraw);
  }

  Future<void> _onLoadParticipants(
    LoadParticipants event,
    Emitter<ParticipantState> emit,
  ) async {
    emit(ParticipantLoading());
    try {
      final participants = await useCases.getParticipants(event.giveawayId);
      emit(ParticipantLoaded(participants));
    } catch (e) {
      emit(ParticipantError(e.toString()));
    }
  }

  Future<void> _onAddParticipant(
    AddParticipantEvent event,
    Emitter<ParticipantState> emit,
  ) async {
    try {
      await useCases.addParticipant(
        giveawayId: event.giveawayId,
        name: event.name,
        contact: event.contact,
      );
      emit(ParticipantLoading()); // fuerza cambio de estado
      final participants = await useCases.getParticipants(event.giveawayId);
      emit(ParticipantLoaded(participants));
    } catch (e) {
      emit(ParticipantError(e.toString()));
    }
  }

  Future<void> _onUpdateParticipant(
    UpdateParticipantEvent event,
    Emitter<ParticipantState> emit,
  ) async {
    try {
      await useCases.updateParticipant(event.participant);
      add(LoadParticipants(giveawayId: event.participant.giveawayId));
    } catch (e) {
      emit(ParticipantError(e.toString()));
    }
  }

  Future<void> _onDeleteParticipant(
    DeleteParticipantEvent event,
    Emitter<ParticipantState> emit,
  ) async {
    try {
      await useCases.deleteParticipant(event.participantId);
      add(LoadParticipants(giveawayId: event.giveawayId));
    } catch (e) {
      emit(ParticipantError(e.toString()));
    }
  }

  Future<void> _onDeleteParticipantsByGiveaway(
    DeleteParticipantsByGiveawayEvent event,
    Emitter<ParticipantState> emit,
  ) async {
    try {
      await useCases.deleteParticipantsByGiveaway(event.giveawayId);
      add(LoadParticipants(giveawayId: event.giveawayId));
    } catch (e) {
      emit(ParticipantError(e.toString()));
    }
  }

  Future<void> _onPreselectParticipants(
    PreselectParticipantsEvent event,
    Emitter<ParticipantState> emit,
  ) async {
    try {
      await useCases.preselectParticipants(
        giveawayId: event.giveawayId,
        count: event.count,
      );

      add(LoadParticipants(giveawayId: event.giveawayId));
    } catch (e) {
      emit(ParticipantError(e.toString()));
    }
  }

  Future<void> _onDrawWinner(
    DrawWinnerEvent event,
    Emitter<ParticipantState> emit,
  ) async {
    try {
      final winner = await useCases.drawWinner(event.giveawayId);

      if (winner == null) {
        emit(const ParticipantError(AppError.noParticipantsToDraw));
        return;
      }

      // Se emite un único estado con el ganador y la lista ya actualizada, en
      // vez de emitir el ganador y encadenar una recarga que lo reemplazaba.
      final participants = await useCases.getParticipants(event.giveawayId);
      emit(WinnerSelected(winner, participants));
    } catch (e) {
      emit(ParticipantError(e.toString()));
    }
  }

  Future<void> _onResetDraw(
    ResetGiveawayDrawEvent event,
    Emitter<ParticipantState> emit,
  ) async {
    try {
      await useCases.resetDraw(event.giveawayId);

      // Se emite la lista ya recargada en vez de encadenar `LoadParticipants`:
      // así la pantalla pasa del resultado viejo al nuevo en un solo estado,
      // sin quedarse en `ParticipantLoading` por medio.
      final participants = await useCases.getParticipants(event.giveawayId);
      emit(ParticipantLoaded(participants));
    } catch (e) {
      emit(ParticipantError(e.toString()));
    }
  }
}
