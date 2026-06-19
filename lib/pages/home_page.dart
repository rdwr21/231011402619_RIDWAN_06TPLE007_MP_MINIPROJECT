import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/login/login_cubit.dart';
import '../cubit/voucher/voucher_cubit.dart';
import '../cubit/voucher/voucher_state.dart';
import '../models/booth_model.dart';
import '../models/user_model.dart';
import '../services/database_service.dart';
import 'history_page.dart';
import 'login_page.dart';
import 'qr_codes_page.dart';
import 'scanner_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          VoucherCubit(DatabaseService.instance)..loadVoucher(user.name),
      child: _HomeView(user: user),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView({required this.user});

  final UserModel user;

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Apakah Anda yakin ingin logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<LoginCubit>().logout();
      if (context.mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginPage()),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final voucherCubit = context.read<VoucherCubit>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Syukuran Fremantle'),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_rounded),
            tooltip: 'QR Code Booth',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const QrCodesPage()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Logout',
            onPressed: () => _confirmLogout(context),
          ),
        ],
      ),
      body: BlocBuilder<VoucherCubit, VoucherState>(
        builder: (context, state) {
          final voucher = state.voucher;

          if (state.status == VoucherStatus.loading || voucher == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return RefreshIndicator(
            onRefresh: () => voucherCubit.loadVoucher(user.name),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Halo, ${user.name} 👋',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${voucher.totalAvailable} dari ${voucher.totalBooth} voucher tersedia',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                ),
                const SizedBox(height: 16),
                ...kBoothCatalog.map(
                  (booth) => _VoucherCard(
                    booth: booth,
                    isAvailable: voucher.isAvailable(booth.id),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        icon: const Icon(Icons.qr_code_scanner_rounded),
                        label: const Text('Scan QR'),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => BlocProvider.value(
                                value: voucherCubit,
                                child: ScannerPage(user: user),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.history_rounded),
                        label: const Text('Riwayat'),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => BlocProvider.value(
                                value: voucherCubit,
                                child: HistoryPage(user: user),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _VoucherCard extends StatelessWidget {
  const _VoucherCard({required this.booth, required this.isAvailable});

  final BoothModel booth;
  final bool isAvailable;

  IconData get _categoryIcon {
    switch (booth.category) {
      case 'Food':
        return Icons.restaurant_rounded;
      case 'Drink':
        return Icons.local_drink_rounded;
      default:
        return Icons.icecream_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isAvailable
              ? colorScheme.primaryContainer
              : colorScheme.surfaceContainerHighest,
          child: Icon(
            _categoryIcon,
            color: isAvailable ? colorScheme.primary : colorScheme.outline,
          ),
        ),
        title: Text(booth.name),
        subtitle: Text(booth.category),
        trailing: Chip(
          label: Text(isAvailable ? 'Tersedia' : 'Terpakai'),
          backgroundColor: isAvailable
              ? colorScheme.primaryContainer
              : colorScheme.surfaceContainerHighest,
          labelStyle: TextStyle(
            color: isAvailable ? colorScheme.primary : colorScheme.outline,
            fontWeight: FontWeight.w600,
          ),
          side: BorderSide.none,
        ),
      ),
    );
  }
}
