import 'package:equatable/equatable.dart';

import '../../models/claim_model.dart';
import '../../models/user_model.dart';

enum AdminStatus { initial, loading, loaded, error }

class AdminState extends Equatable {
  final AdminStatus status;
  final int totalParticipants;
  final Map<String, int> claimCountPerBooth;
  final List<ClaimModel> recentClaims;
  final List<UserModel> participants;
  final String? message;

  const AdminState({
    this.status = AdminStatus.initial,
    this.totalParticipants = 0,
    this.claimCountPerBooth = const {},
    this.recentClaims = const [],
    this.participants = const [],
    this.message,
  });

  int get totalClaims =>
      claimCountPerBooth.values.fold(0, (sum, value) => sum + value);

  AdminState copyWith({
    AdminStatus? status,
    int? totalParticipants,
    Map<String, int>? claimCountPerBooth,
    List<ClaimModel>? recentClaims,
    List<UserModel>? participants,
    String? message,
  }) {
    return AdminState(
      status: status ?? this.status,
      totalParticipants: totalParticipants ?? this.totalParticipants,
      claimCountPerBooth: claimCountPerBooth ?? this.claimCountPerBooth,
      recentClaims: recentClaims ?? this.recentClaims,
      participants: participants ?? this.participants,
      message: message,
    );
  }

  @override
  List<Object?> get props => [
        status,
        totalParticipants,
        claimCountPerBooth,
        recentClaims,
        participants,
        message,
      ];
}
