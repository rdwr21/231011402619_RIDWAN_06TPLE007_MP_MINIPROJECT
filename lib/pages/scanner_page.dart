import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../cubit/voucher/voucher_cubit.dart';
import '../cubit/voucher/voucher_state.dart';
import '../models/user_model.dart';

class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key, required this.user});

  final UserModel user;

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool _isProcessing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_isProcessing) return;
    final barcode = capture.barcodes.firstOrNull;
    final rawValue = barcode?.rawValue;
    if (rawValue == null || rawValue.isEmpty) return;

    setState(() => _isProcessing = true);
    context.read<VoucherCubit>().onBoothScanned(widget.user.name, rawValue);
  }

  void _resumeScanning() {
    if (mounted) setState(() => _isProcessing = false);
  }

  Future<void> _showConfirmDialog(String boothName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Klaim'),
        content: Text('Gunakan voucher $boothName sekarang?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Konfirmasi'),
          ),
        ],
      ),
    );

    if (!mounted) return;
    final cubit = context.read<VoucherCubit>();

    if (confirmed == true) {
      await cubit.confirmClaim(widget.user.name);
    } else {
      cubit.cancelPending();
      _resumeScanning();
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan QR Booth')),
      body: BlocListener<VoucherCubit, VoucherState>(
        listener: (context, state) {
          switch (state.status) {
            case VoucherStatus.confirming:
              if (state.pendingBooth != null) {
                _showConfirmDialog(state.pendingBooth!.name);
              }
              break;
            case VoucherStatus.alreadyUsed:
              _showSnackBar(
                state.message ?? 'Voucher sudah digunakan.',
                isError: true,
              );
              context.read<VoucherCubit>().cancelPending();
              _resumeScanning();
              break;
            case VoucherStatus.claimSuccess:
              _showSnackBar(state.message ?? 'Klaim berhasil.');
              _resumeScanning();
              break;
            case VoucherStatus.error:
              _showSnackBar(
                state.message ?? 'Terjadi kesalahan.',
                isError: true,
              );
              _resumeScanning();
              break;
            default:
              break;
          }
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            MobileScanner(controller: _controller, onDetect: _onDetect),
            const _ScannerOverlay(),
            Positioned(
              bottom: 32,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Text(
                    'Arahkan kamera ke QR booth',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension _FirstOrNull<T> on List<T> {
  T? get firstOrNull => isEmpty ? null : first;
}

class _ScannerOverlay extends StatelessWidget {
  const _ScannerOverlay();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 260,
        height: 260,
        decoration: BoxDecoration(
          border: Border.all(
            color: Theme.of(context).colorScheme.primary,
            width: 3,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }
}
