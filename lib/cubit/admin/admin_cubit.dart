import 'package:flutter_bloc/flutter_bloc.dart';

import '../../services/database_service.dart';
import 'admin_state.dart';

/// Cubit untuk dashboard admin: statistik klaim per booth, klaim
/// terbaru seluruh peserta, dan aksi reset voucher peserta.
class AdminCubit extends Cubit<AdminState> {
  AdminCubit(this._db) : super(const AdminState());

  final DatabaseService _db;

  Future<void> loadDashboard() async {
    emit(state.copyWith(status: AdminStatus.loading));

    final totalParticipants = await _db.getTotalParticipants();
    final claimCountPerBooth = await _db.getClaimCountPerBooth();
    final recentClaims = await _db.getAllClaims(limit: 20);
    final participants = await _db.getParticipants();

    emit(state.copyWith(
      status: AdminStatus.loaded,
      totalParticipants: totalParticipants,
      claimCountPerBooth: claimCountPerBooth,
      recentClaims: recentClaims,
      participants: participants,
    ));
  }

  Future<void> resetVoucher(String userName) async {
    await _db.resetVoucher(userName);
    await loadDashboard();
    emit(state.copyWith(message: 'Voucher milik $userName berhasil direset.'));
  }
}
