// lib/screens/qr_scanner_screen.dart
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';

class QrScannerScreen extends StatefulWidget {
  final Map<String, dynamic> activity;
  const QrScannerScreen({super.key, required this.activity});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  bool _scanning = true;
  String? _resultMessage;
  bool _success = false;
  final MobileScannerController _controller = MobileScannerController();

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (!_scanning) return;
    final barcode = capture.barcodes.first;
    final rawValue = barcode.rawValue;
    if (rawValue == null) return;

    setState(() => _scanning = false);
    _controller.stop();

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => _resultMessage = 'GPS tidak aktif. Aktifkan lokasi terlebih dahulu.');
        return;
      }
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        setState(() => _resultMessage = 'Izin lokasi ditolak secara permanen.');
        return;
      }

      final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token') ?? '';

      final int activityId = (widget.activity['id'] is String)
          ? int.parse(widget.activity['id'])
          : (widget.activity['id'] as int? ?? 0);

      final result = await ApiService.submitAttendance(
        token: token,
        activityId: activityId,
        qrToken: rawValue,
        latitude: position.latitude,
        longitude: position.longitude,
      );

      setState(() {
        _success = true;
        _resultMessage = result['message'] ?? 'Absensi berhasil disimpan!';
      });
    } catch (e) {
      setState(() {
        _success = false;
        _resultMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text('Scan QR: ${widget.activity['title'] ?? 'Kegiatan'}'),
      ),
      body: _resultMessage != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _success ? Icons.check_circle_outline_rounded : Icons.error_outline_rounded,
                        color: _success ? AppColors.accent : AppColors.danger,
                        size: 80,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        _success ? 'Sukses!' : 'Gagal!',
                        style: TextStyle(
                            color: _success ? AppColors.accent : AppColors.danger,
                            fontSize: 22,
                            fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _resultMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: _success ? AppColors.anggotaGradient : null,
                            color: _success ? null : AppColors.danger,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ElevatedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12))),
                            child: const Text('KEMBALI', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                          ),
                        ),
                      ),
                      if (!_success) ...[
                        const SizedBox(height: 14),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _scanning = true;
                              _resultMessage = null;
                            });
                            _controller.start();
                          },
                          child: const Text('Coba Scan Lagi',
                              style: TextStyle(color: AppColors.primaryLight, fontWeight: FontWeight.bold)),
                        ),
                      ]
                    ],
                  ),
                ),
              ),
            )
          : Stack(
              children: [
                MobileScanner(
                  controller: _controller,
                  onDetect: _onDetect,
                ),
                // Overlay scanner frame
                Center(
                  child: Container(
                    width: 260,
                    height: 260,
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.primary, width: 3),
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 50,
                  left: 24,
                  right: 24,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                          color: AppColors.bgCard.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border)),
                      child: const Text(
                        'Arahkan kamera ke QR Code kegiatan',
                        style: TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w500),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
