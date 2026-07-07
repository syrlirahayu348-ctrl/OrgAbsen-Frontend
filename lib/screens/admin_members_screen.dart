// lib/screens/admin_members_screen.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';

class AdminMembersScreen extends StatefulWidget {
  final String? organisasi;
  const AdminMembersScreen({super.key, this.organisasi});

  @override
  State<AdminMembersScreen> createState() => _AdminMembersScreenState();
}

class _AdminMembersScreenState extends State<AdminMembersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<dynamic> _members = [];
  String _userRole = '';
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        _loadMembers();
      }
    });
    _loadMembers();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadMembers() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token') ?? '';

      String status = 'pending';
      if (_tabController.index == 1) {
        status = 'approved';
      } else if (_tabController.index == 2) {
        status = 'rejected';
      } else if (_tabController.index == 3) {
        status = 'inactive';
      }

      final role = prefs.getString('user_role') ?? 'pengurus';
      final data = await ApiService.getMembers(token, status: status, organisasi: widget.organisasi);
      setState(() {
        _members = data;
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

  Future<void> _updateStatus(int userId, String status, {String? alasan}) async {
    setState(() => _loading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token') ?? '';

      await ApiService.updateMemberStatus(
        token: token,
        userId: userId,
        status: status,
        alasanPenolakan: alasan,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(status == 'approved'
              ? 'Anggota berhasil disetujui!'
              : status == 'inactive'
                  ? 'Anggota berhasil dinonaktifkan!'
                  : 'Anggota telah ditolak.'),
          backgroundColor: status == 'approved' ? AppColors.accent : AppColors.danger,
        ),
      );
      _loadMembers();
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  void _showRejectDialog(int userId, String name) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.bgCard,
          title: const Text('Tolak Pendaftaran', style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Masukkan alasan penolakan untuk $name:',
                  style: const TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  hintText: 'Contoh: Data tidak lengkap',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _updateStatus(userId, 'rejected', alasan: controller.text.trim());
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
              child: const Text('Tolak', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteMember(int userId, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.bgCard,
          title: const Text('Hapus Anggota', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
          content: Text('Apakah Anda yakin ingin menghapus anggota "$name"? Tindakan ini permanen.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
              child: const Text('Hapus', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      setState(() => _loading = true);
      try {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('auth_token') ?? '';
        await ApiService.deleteMember(token, userId);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Anggota berhasil dihapus!'),
            backgroundColor: AppColors.accent,
          ),
        );
        _loadMembers();
      } catch (e) {
        setState(() {
          _error = e.toString().replaceFirst('Exception: ', '');
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(widget.organisasi != null ? 'Anggota: ${widget.organisasi}' : 'Kelola Pendaftaran'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primaryLight,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: 'Pending'),
            Tab(text: 'Disetujui'),
            Tab(text: 'Ditolak'),
            Tab(text: 'Nonaktif'),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Text(_error!,
                        style: const TextStyle(color: AppColors.danger),
                        textAlign: TextAlign.center),
                  ),
                )
              : _members.isEmpty
                  ? const Center(
                      child: Text(
                        'Tidak ada anggota di tab ini.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadMembers,
                      color: AppColors.primary,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: _members.length,
                        itemBuilder: (context, index) {
                          final member = _members[index];
                          final status = member['status'] ?? 'pending';
                          return Container(
                            margin: const EdgeInsets.only(bottom: 14),
                            decoration: BoxDecoration(
                              color: AppColors.bgCard,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(16),
                              title: Text(
                                member['name'] ?? '-',
                                style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 6),
                                  Text(
                                    member['email'] ?? '-',
                                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                                  ),
                                  if (member['nomor_anggota'] != null) ...[
                                    const SizedBox(height: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        'Devisi: ${member['nomor_anggota']}',
                                        style: const TextStyle(
                                            color: AppColors.primaryLight,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 11),
                                      ),
                                    ),
                                  ],
                                  if (status == 'rejected' &&
                                      member['alasan_penolakan'] != null) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      'Alasan: ${member['alasan_penolakan']}',
                                      style: const TextStyle(color: AppColors.danger, fontSize: 12),
                                    ),
                                  ]
                                ],
                              ),
                              trailing: status == 'pending'
                                  ? Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.check_circle_outline_rounded,
                                              color: AppColors.accent),
                                          onPressed: () => _updateStatus(
                                              member['id'], 'approved'),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.cancel_outlined,
                                              color: AppColors.danger),
                                          onPressed: () => _showRejectDialog(
                                              member['id'], member['name']),
                                        ),
                                      ],
                                    )
                                  : status == 'approved'
                                      ? TextButton.icon(
                                          onPressed: () => _updateStatus(member['id'], 'inactive'),
                                          icon: const Icon(Icons.block_rounded, size: 14, color: AppColors.danger),
                                          label: const Text('Nonaktifkan', style: TextStyle(color: AppColors.danger, fontSize: 11, fontWeight: FontWeight.bold)),
                                          style: TextButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            backgroundColor: AppColors.danger.withValues(alpha: 0.1),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                          ),
                                        )
                                      : status == 'inactive'
                                          ? (_userRole == 'admin'
                                              ? Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    TextButton.icon(
                                                      onPressed: () => _updateStatus(member['id'], 'approved'),
                                                      icon: const Icon(Icons.check_circle_outline_rounded, size: 14, color: AppColors.accent),
                                                      label: const Text('Aktifkan', style: TextStyle(color: AppColors.accent, fontSize: 11, fontWeight: FontWeight.bold)),
                                                      style: TextButton.styleFrom(
                                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                        backgroundColor: AppColors.accent.withValues(alpha: 0.1),
                                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    TextButton.icon(
                                                      onPressed: () => _deleteMember(member['id'], member['name']),
                                                      icon: const Icon(Icons.delete_forever_rounded, size: 14, color: AppColors.danger),
                                                      label: const Text('Hapus', style: TextStyle(color: AppColors.danger, fontSize: 11, fontWeight: FontWeight.bold)),
                                                      style: TextButton.styleFrom(
                                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                        backgroundColor: AppColors.danger.withValues(alpha: 0.1),
                                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                                      ),
                                                    ),
                                                  ],
                                                )
                                              : Container(
                                                  padding: const EdgeInsets.symmetric(
                                                      horizontal: 10, vertical: 6),
                                                  decoration: BoxDecoration(
                                                    color: AppColors.danger.withValues(alpha: 0.15),
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                  child: const Text(
                                                    'NONAKTIF',
                                                    style: TextStyle(
                                                        color: AppColors.danger,
                                                        fontWeight: FontWeight.bold,
                                                        fontSize: 10),
                                                  ),
                                                ))
                                          : Container(
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 10, vertical: 6),
                                              decoration: BoxDecoration(
                                                color: AppColors.danger.withValues(alpha: 0.15),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: const Text(
                                                'DITOLAK',
                                                style: TextStyle(
                                                    color: AppColors.danger,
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
