/// Merepresentasikan satu baris pada tabel `claims`, yaitu jejak
/// (log) setiap penggunaan voucher oleh peserta pada booth tertentu.
class ClaimModel {
  final int? id;
  final String userName;
  final String boothId;
  final String claimedAt; // disimpan sebagai ISO 8601 string

  const ClaimModel({
    this.id,
    required this.userName,
    required this.boothId,
    required this.claimedAt,
  });

  factory ClaimModel.fromMap(Map<String, dynamic> map) {
    return ClaimModel(
      id: map['id'] as int?,
      userName: map['user_name'] as String,
      boothId: map['booth_id'] as String,
      claimedAt: map['claimed_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'user_name': userName,
      'booth_id': boothId,
      'claimed_at': claimedAt,
    };
  }

  DateTime get claimedAtDate => DateTime.parse(claimedAt);
}
