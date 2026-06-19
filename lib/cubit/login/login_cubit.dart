import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/database_service.dart';
import 'login_state.dart';

/// Cubit untuk proses login, penyimpanan session, dan logout.
///
/// Login menggunakan nama peserta + password default acara (sama
/// untuk semua peserta maupun admin: lihat [defaultPassword]).
/// Session disimpan secara lokal lewat SharedPreferences supaya
/// pengguna tidak perlu login ulang setiap membuka aplikasi.
class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._db) : super(const LoginState());

  final DatabaseService _db;

  static const String defaultPassword = 'syukuran2026';
  static const String _prefsKeyName = 'session_user_name';

  Future<void> loadParticipants() async {
    final users = await _db.getAllUsers();
    emit(state.copyWith(participants: users));
  }

  Future<void> login(String name, String password) async {
    if (name.trim().isEmpty) {
      emit(state.copyWith(
        status: LoginStatus.failure,
        errorMessage: 'Silakan pilih nama peserta terlebih dahulu.',
      ));
      return;
    }

    emit(state.copyWith(status: LoginStatus.loading));

    if (password != defaultPassword) {
      emit(state.copyWith(
        status: LoginStatus.failure,
        errorMessage: 'Password salah. Silakan coba lagi.',
      ));
      return;
    }

    final user = await _db.getUserByName(name);
    if (user == null) {
      emit(state.copyWith(
        status: LoginStatus.failure,
        errorMessage: 'Nama peserta tidak ditemukan.',
      ));
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKeyName, user.name);

    emit(state.copyWith(status: LoginStatus.success, user: user));
  }

  /// Dipanggil saat aplikasi dibuka, untuk memeriksa apakah ada
  /// session login yang masih tersimpan.
  Future<void> checkSession() async {
    emit(state.copyWith(status: LoginStatus.loading));
    final prefs = await SharedPreferences.getInstance();
    final savedName = prefs.getString(_prefsKeyName);

    if (savedName == null) {
      emit(state.copyWith(status: LoginStatus.initial));
      return;
    }

    final user = await _db.getUserByName(savedName);
    if (user == null) {
      await prefs.remove(_prefsKeyName);
      emit(state.copyWith(status: LoginStatus.initial));
      return;
    }

    emit(state.copyWith(status: LoginStatus.success, user: user));
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsKeyName);
    emit(const LoginState());
  }
}
