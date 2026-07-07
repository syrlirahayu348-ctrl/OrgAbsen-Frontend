// lib/screens/role_selection_screen.dart
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.width > 600;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Header Logo
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        blurRadius: 30,
                        spreadRadius: 5,
                      )
                    ],
                  ),
                  child: const Icon(Icons.groups_rounded, color: Colors.white, size: 48),
                ),
                const SizedBox(height: 28),
                const Text(
                  'Absensi & Kegiatan',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Organisasi Digital',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Pilih gerbang masuk untuk melanjutkan ke dalam aplikasi',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 48),

                // Selection Columns (Cards)
                isTablet
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(child: _buildRoleCard(context, isAnggota: true)),
                          const SizedBox(width: 20),
                          Expanded(child: _buildRoleCard(context, isAnggota: false)),
                        ],
                      )
                    : Column(
                        children: [
                          _buildRoleCard(context, isAnggota: true),
                          const SizedBox(height: 20),
                          _buildRoleCard(context, isAnggota: false),
                        ],
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleCard(BuildContext context, {required bool isAnggota}) {
    final title = isAnggota ? 'Anggota Organisasi' : 'Pengurus Organisasi';
    final desc = isAnggota
        ? 'Masuk untuk melakukan scan presensi barcode, melihat riwayat kehadiran, dan profile.'
        : 'Masuk untuk mengelola kegiatan (buat, edit, hapus), verifikasi anggota, dan rekap absensi.';
    final icon = isAnggota ? Icons.assignment_ind_rounded : Icons.admin_panel_settings_rounded;
    final gradient = isAnggota ? AppColors.anggotaGradient : AppColors.pengurusGradient;
    final shadowColor = isAnggota ? AppColors.accent : AppColors.info;

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => LoginScreen(role: isAnggota ? 'anggota' : 'pengurus'),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 180),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: shadowColor.withValues(alpha: 0.05),
              blurRadius: 20,
              spreadRadius: 2,
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon with gradient background circle
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: Colors.white, size: 28),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              desc,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  'Masuk Gerbang',
                  style: TextStyle(
                    color: isAnggota ? AppColors.accentLight : AppColors.info,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.arrow_forward_rounded,
                  color: isAnggota ? AppColors.accentLight : AppColors.info,
                  size: 14,
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
