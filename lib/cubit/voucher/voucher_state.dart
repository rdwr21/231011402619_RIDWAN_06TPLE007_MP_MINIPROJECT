import 'package:equatable/equatable.dart';

import '../../models/booth_model.dart';
import '../../models/claim_model.dart';
import '../../models/voucher_model.dart';

enum VoucherStatus {
  initial,
  loading,
  loaded,
  confirming,
  alreadyUsed,
  claimSuccess,
  error,
}

class VoucherState extends Equatable {
  final VoucherStatus status;
  final VoucherModel? voucher;
  final List<ClaimModel> history;
  final BoothModel? pendingBooth;
  final String? message;

  const VoucherState({
    this.status = VoucherStatus.initial,
    this.voucher,
    this.history = const [],
    this.pendingBooth,
    this.message,
  });

  VoucherState copyWith({
    VoucherStatus? status,
    VoucherModel? voucher,
    List<ClaimModel>? history,
    BoothModel? pendingBooth,
    String? message,
    bool clearPendingBooth = false,
  }) {
    return VoucherState(
      status: status ?? this.status,
      voucher: voucher ?? this.voucher,
      history: history ?? this.history,
      pendingBooth:
          clearPendingBooth ? null : (pendingBooth ?? this.pendingBooth),
      message: message,
    );
  }

  @override
  List<Object?> get props =>
      [status, voucher, history, pendingBooth, message];
}
