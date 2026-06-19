import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cubit/login/login_cubit.dart';
import 'cubit/login/login_state.dart';
import 'pages/admin_page.dart';
import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'services/database_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SyukuranFremantleApp());
}

class SyukuranFremantleApp extends StatelessWidget {
  const SyukuranFremantleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LoginCubit(DatabaseService.instance)..checkSession(),
      child: MaterialApp(
        title: 'Syukuran Fremantle',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF2E7D32),
          ),
        ),
        home: const _AppRoot(),
      ),
    );
  }
}

/// Widget gerbang aplikasi: menentukan halaman awal berdasarkan status
/// session login (peserta -> [HomePage], admin -> [AdminPage], belum
/// login -> [LoginPage]).
class _AppRoot extends StatelessWidget {
  const _AppRoot();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LoginCubit, LoginState>(
      builder: (context, state) {
        if (state.status == LoginStatus.loading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (state.status == LoginStatus.success && state.user != null) {
          return state.user!.isAdmin
              ? const AdminPage()
              : HomePage(user: state.user!);
        }

        return const LoginPage();
      },
    );
  }
}
