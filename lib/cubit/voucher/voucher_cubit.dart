import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/claim_model.dart';
import '../../services/database_service.dart';
import '../../services/qr_service.dart';
import 'voucher_state.dart';

/// Cubit yang mengelola status voucher peserta, riwayat klaim, dan
/// seluruh alur scan -> cek voucher -> konfirmasi -> klaim.
class VoucherCubit extends Cubit<VoucherState> {
  VoucherCubit(this._db) : super(const VoucherState());

  final DatabaseService _db;

  Future<void> loadVoucher(String userName) async {
    emit(state.copyWith(status: VoucherStatus.loading));
    final voucher = await _db.getVoucher(userName);
    emit(state.copyWith(status: VoucherStatus.loaded, voucher: voucher));
  }

  Future<void> loadHistory(String userName) async {
    final history = await _db.getClaimsByUser(userName);
    emit(state.copyWith(history: history));
  }

  /// Dipanggil ketika QR booth berhasil di-scan.
  ///
  /// - Jika kode tidak dikenali sebagai booth manapun -> status `error`.
  /// - Jika voucher booth tersebut sudah dipakai -> status `alreadyUsed`.
  /// - Jika masih tersedia -> status `confirming`, menunggu konfirmasi
  ///   pengguna lewat [confirmClaim] atau [cancelPending].
  Future<void> onBoothScanned(String userName, String rawCode) async {
    final booth = QrService.resolveBooth(rawCode);

    if (booth == null) {
      emit(state.copyWith(
        status: VoucherStatus.error,
        message: 'QR tidak dikenali. Pastikan scan QR booth yang valid.',
        clearPendingBooth: true,
      ));
      return;
    }

    final voucher = state.voucher ?? await _db.getVoucher(userName);

    if (!voucher.isAvailable(booth.id)) {
      emit(state.copyWith(
        status: VoucherStatus.alreadyUsed,
        voucher: voucher,
        pendingBooth: booth,
        message: 'Voucher ${booth.name} sudah digunakan sebelumnya.',
      ));
      return;
    }

    emit(state.copyWith(
      status: VoucherStatus.confirming,
      voucher: voucher,
      pendingBooth: booth,
    ));
  }

  /// Mengkonfirmasi klaim voucher untuk booth yang sedang pending:
  /// mengubah status voucher di SQLite menjadi terpakai, dan mencatat
  /// baris baru pada tabel `claims`.
  Future<void> confirmClaim(String userName) async {
    final booth = state.pendingBooth;
    if (booth == null) return;

    await _db.updateVoucherField(userName, booth.id, 0);
    await _db.insertClaim(
      ClaimModel(
        userName: userName,
        boothId: booth.id,
        claimedAt: DateTime.now().toIso8601String(),
      ),
    );

    final updatedVoucher = await _db.getVoucher(userName);
    final updatedHistory = await _db.getClaimsByUser(userName);

    emit(state.copyWith(
      status: VoucherStatus.claimSuccess,
      voucher: updatedVoucher,
      history: updatedHistory,
      message: 'Voucher ${booth.name} berhasil digunakan.',
      clearPendingBooth: true,
    ));
  }

  /// Membatalkan dialog konfirmasi / peringatan yang sedang tampil,
  /// dan mengembalikan state ke `loaded` agar proses scan bisa lanjut.
  void cancelPending() {
    emit(state.copyWith(
      status: VoucherStatus.loaded,
      clearPendingBooth: true,
    ));
  }
}
