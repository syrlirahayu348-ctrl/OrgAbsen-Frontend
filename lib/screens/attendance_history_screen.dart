// lib/screens/attendance_history_screen.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';

class AttendanceHistoryScreen extends StatefulWidget {
  const AttendanceHistoryScreen({super.key});

  @override
  State<AttendanceHistoryScreen> createState() =>
      _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState extends State<AttendanceHistoryScreen> {
  List<dynamic> _attendances = [];
  String _userRole = '';
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token') ?? '';
      final role = prefs.getString('user_role') ?? 'anggota';
      final data = await ApiService.getAttendanceHistory(token);
      setState(() {
        _attendances = data;
        _userRole = role;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(_userRole == 'admin' ? 'Kehadiran Anggota' : 'Riwayat Kehadiran'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(_error!, style: const TextStyle(color: AppColors.danger), textAlign: TextAlign.center),
                  ),
                )
              : _attendances.isEmpty
                  ? const Center(
                      child: Text('Belum ada riwayat kehadiran.', style: TextStyle(color: AppColors.textSecondary)),
                    )
                  : RefreshIndicator(
                      onRefresh: _load,
                      color: AppColors.primary,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: _attendances.length,
                        itemBuilder: (context, index) {
                          final item = _attendances[index];
                          final activity = item['activity'] ?? {};
                          final isValid = item['is_valid'] == true || item['is_valid'] == 1;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 14),
                            decoration: BoxDecoration(
                              color: AppColors.bgCard,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                              leading: CircleAvatar(
                                backgroundColor: isValid ? AppColors.accent.withValues(alpha: 0.15) : AppColors.danger.withValues(alpha: 0.15),
                                child: Icon(
                                  isValid ? Icons.check_circle_outline_rounded : Icons.cancel_outlined,
                                  color: isValid ? AppColors.accent : AppColors.danger,
                                ),
                              ),
                              title: Text(
                                activity['title'] ?? 'Kegiatan',
                                style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (_userRole == 'admin') ...[
                                      Text(
                                        'Oleh: ${item['user_name'] ?? '-'} (${item['user_org'] ?? '-'})',
                                        style: const TextStyle(color: AppColors.primaryLight, fontSize: 13, fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 2),
                                    ],
                                    Text(
                                      item['scanned_at'] ?? '-',
                                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: isValid ? AppColors.accent.withValues(alpha: 0.15) : AppColors.danger.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  isValid ? 'VALID' : 'INVALID',
                                  style: TextStyle(
                                      color: isValid ? AppColors.accent : AppColors.danger,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 10),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}
