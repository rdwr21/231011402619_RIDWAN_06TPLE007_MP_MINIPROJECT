import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/voucher/voucher_cubit.dart';
import '../cubit/voucher/voucher_state.dart';
import '../models/booth_model.dart';
import '../models/user_model.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key, required this.user});

  final UserModel user;

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  @override
  void initState() {
    super.initState();
    context.read<VoucherCubit>().loadHistory(widget.user.name);
  }

  String _formatDate(DateTime date) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(date.day)}/${two(date.month)}/${date.year} '
        '${two(date.hour)}:${two(date.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Klaim')),
      body: BlocBuilder<VoucherCubit, VoucherState>(
        builder: (context, state) {
          final history = state.history;

          if (history.isEmpty) {
            return const Center(child: Text('Belum ada riwayat klaim.'));
          }

          return RefreshIndicator(
            onRefresh: () =>
                context.read<VoucherCubit>().loadHistory(widget.user.name),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: history.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final claim = history[index];
                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.check_rounded),
                    ),
                    title: Text(boothNameFor(claim.boothId)),
                    subtitle: Text(_formatDate(claim.claimedAtDate)),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
