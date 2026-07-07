// lib/screens/register_screen.dart
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';

class RegisterScreen extends StatefulWidget {
  final String initialRole;
  const RegisterScreen({super.key, this.initialRole = 'anggota'});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _organisasiController = TextEditingController();
  late String _selectedRole;
  List<String> _organizations = [];
  bool _loadingOrgs = false;
  List<String> _divisionsList = [];
  bool _loadingDivisions = false;
  String? _selectedDivision;

  bool _loading = false;
  String? _error;
  String? _successMessage;

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _nomorAnggotaController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordConfirmController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.initialRole;
    _loadOrganizations();
  }

  Future<void> _loadDivisions(String orgName) async {
    setState(() {
      _loadingDivisions = true;
      _divisionsList = [];
      _selectedDivision = null;
      _nomorAnggotaController.clear();
    });
    try {
      final list = await ApiService.getPublicDivisions(orgName);
      setState(() {
        _divisionsList = list;
        _loadingDivisions = false;
      });
    } catch (e) {
      setState(() => _loadingDivisions = false);
    }
  }

  Future<void> _loadOrganizations() async {
    setState(() => _loadingOrgs = true);
    try {
      final list = await ApiService.getOrganizations();
      setState(() {
        _organizations = list;
        _loadingOrgs = false;
      });
    } catch (e) {
      setState(() => _loadingOrgs = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _organisasiController.dispose();
    _nomorAnggotaController.dispose();
    _passwordController.dispose();
    _passwordConfirmController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final organisasi = _organisasiController.text.trim();
    final nomorAnggota = _nomorAnggotaController.text.trim();
    final password = _passwordController.text;
    final passwordConfirm = _passwordConfirmController.text;

    if (name.isEmpty || email.isEmpty || password.isEmpty || organisasi.isEmpty) {
      setState(() => _error = 'Nama, email, organisasi, dan password wajib diisi.');
      return;
    }

    if (!RegExp(r'^[a-zA-Z0-9._%+-]+@gmail\.com$').hasMatch(email)) {
      setState(() => _error = 'Email harus menggunakan alamat Gmail asli (akhiran @gmail.com).');
      return;
    }

    if (password != passwordConfirm) {
      setState(() => _error = 'Konfirmasi password tidak cocok.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _successMessage = null;
    });

    try {
      final res = await ApiService.register(
        name: name,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirm,
        role: _selectedRole,
        organisasi: organisasi,
        nomorAnggota: nomorAnggota.isNotEmpty ? nomorAnggota : null,
      );

      setState(() {
        _successMessage = res['message'] ?? 'Pendaftaran berhasil!';
      });
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Daftar Anggota'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
            child: _successMessage != null
                ? Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.bgCard,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.check_circle_outline_rounded,
                          color: AppColors.accent,
                          size: 80,
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Pendaftaran Berhasil!',
                          style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _successMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
                        ),
                        const SizedBox(height: 32),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ElevatedButton(
                              onPressed: () => Navigator.of(context).pop(),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                              ),
                              child: const Text(
                                'KEMBALI KE LOGIN',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : Column(
                    children: [
                      const Text(
                        'Bergabung Organisasi Resmi',
                        style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Lengkapi formulir pendaftaran di bawah ini',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                      ),
                      const SizedBox(height: 30),
                      // Card Form
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppColors.bgCard,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            // Nama
                            TextField(
                              controller: _nameController,
                              style: const TextStyle(color: AppColors.textPrimary),
                              decoration: const InputDecoration(
                                labelText: 'Nama Lengkap',
                                prefixIcon: Icon(Icons.person_rounded),
                              ),
                            ),
                            const SizedBox(height: 16),
                             // Email
                             TextField(
                               controller: _emailController,
                               keyboardType: TextInputType.emailAddress,
                               style: const TextStyle(color: AppColors.textPrimary),
                               decoration: const InputDecoration(
                                 labelText: 'Email Resmi',
                                 prefixIcon: Icon(Icons.email_rounded),
                               ),
                             ),
                             const SizedBox(height: 16),
                             // Daftar Sebagai (Role)
                             DropdownButtonFormField<String>(
                               initialValue: _selectedRole,
                               dropdownColor: AppColors.bgCard,
                               style: const TextStyle(color: AppColors.textPrimary),
                               decoration: const InputDecoration(
                                 labelText: 'Daftar Sebagai',
                                 prefixIcon: Icon(Icons.people_alt_rounded),
                               ),
                               items: const [
                                 DropdownMenuItem(
                                   value: 'anggota',
                                   child: Text('Anggota'),
                                 ),
                                 DropdownMenuItem(
                                   value: 'pengurus',
                                   child: Text('Pengurus'),
                                 ),
                               ],
                               onChanged: (val) {
                                 if (val != null) {
                                   setState(() {
                                     _selectedRole = val;
                                     _organisasiController.clear();
                                     _divisionsList = [];
                                     _selectedDivision = null;
                                     _nomorAnggotaController.clear();
                                   });
                                 }
                               },
                             ),
                             const SizedBox(height: 16),
                             // Organisasi
                             _selectedRole == 'pengurus'
                                 ? TextField(
                                     controller: _organisasiController,
                                     style: const TextStyle(color: AppColors.textPrimary),
                                     decoration: const InputDecoration(
                                       labelText: 'Nama Organisasi Baru',
                                       prefixIcon: Icon(Icons.corporate_fare_rounded),
                                     ),
                                   )
                                 : _loadingOrgs
                                     ? const Center(
                                         child: Padding(
                                           padding: EdgeInsets.symmetric(vertical: 8.0),
                                           child: CircularProgressIndicator(color: AppColors.primary),
                                         ),
                                       )
                                     : _organizations.isEmpty
                                         ? Container(
                                             width: double.infinity,
                                             padding: const EdgeInsets.all(12),
                                             decoration: BoxDecoration(
                                               color: AppColors.danger.withValues(alpha: 0.1),
                                               borderRadius: BorderRadius.circular(10),
                                               border: Border.all(color: AppColors.danger.withValues(alpha: 0.3)),
                                             ),
                                             child: const Text(
                                               'Tidak ada organisasi terdaftar. Pengurus Anda harus mendaftar terlebih dahulu.',
                                               style: TextStyle(color: AppColors.danger, fontSize: 12),
                                               textAlign: TextAlign.center,
                                             ),
                                           )
                                         : DropdownButtonFormField<String>(
                                             dropdownColor: AppColors.bgCard,
                                             style: const TextStyle(color: AppColors.textPrimary),
                                             decoration: const InputDecoration(
                                               labelText: 'Pilih Organisasi',
                                               prefixIcon: Icon(Icons.corporate_fare_rounded),
                                             ),
                                             items: _organizations.map((org) {
                                               return DropdownMenuItem<String>(
                                                 value: org,
                                                 child: Text(org),
                                               );
                                             }).toList(),
                                             onChanged: (val) {
                                               if (val != null) {
                                                 setState(() {
                                                   _organisasiController.text = val;
                                                 });
                                                 _loadDivisions(val);
                                               }
                                             },
                                           ),
                             const SizedBox(height: 16),
                              // Devisi
                              if (_selectedRole == 'anggota') ...[
                                if (_loadingDivisions)
                                  const Center(
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(vertical: 8.0),
                                      child: CircularProgressIndicator(color: AppColors.primary),
                                    ),
                                  )
                                else if (_organisasiController.text.isNotEmpty) ...[
                                  _divisionsList.isEmpty
                                      ? Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: AppColors.danger.withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(10),
                                            border: Border.all(color: AppColors.danger.withValues(alpha: 0.3)),
                                          ),
                                          child: const Text(
                                            'Organisasi ini belum memiliki devisi terdaftar. Silakan hubungi pengurus Anda.',
                                            style: TextStyle(color: AppColors.danger, fontSize: 12),
                                            textAlign: TextAlign.center,
                                          ),
                                        )
                                      : DropdownButtonFormField<String>(
                                          dropdownColor: AppColors.bgCard,
                                          // ignore: deprecated_member_use
                                          value: _selectedDivision,
                                          style: const TextStyle(color: AppColors.textPrimary),
                                          decoration: const InputDecoration(
                                            labelText: 'Pilih Devisi',
                                            prefixIcon: Icon(Icons.work_rounded),
                                          ),
                                          items: _divisionsList.map((div) {
                                            return DropdownMenuItem<String>(
                                              value: div,
                                              child: Text(div),
                                            );
                                          }).toList(),
                                          onChanged: (val) {
                                            setState(() {
                                              _selectedDivision = val;
                                              if (val != null) {
                                                _nomorAnggotaController.text = val;
                                              }
                                            });
                                          },
                                        ),
                                  const SizedBox(height: 16),
                                ],
                              ],
                            // Password
                            TextField(
                              controller: _passwordController,
                              obscureText: true,
                              style: const TextStyle(color: AppColors.textPrimary),
                              decoration: const InputDecoration(
                                labelText: 'Password',
                                prefixIcon: Icon(Icons.lock_rounded),
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Password Confirm
                            TextField(
                              controller: _passwordConfirmController,
                              obscureText: true,
                              style: const TextStyle(color: AppColors.textPrimary),
                              decoration: const InputDecoration(
                                labelText: 'Konfirmasi Password',
                                prefixIcon: Icon(Icons.lock_outline_rounded),
                              ),
                            ),
                            if (_error != null) ...[
                              const SizedBox(height: 16),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.danger.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: AppColors.danger.withValues(alpha: 0.5)),
                                ),
                                child: Text(
                                  _error!,
                                  style: const TextStyle(color: AppColors.danger, fontSize: 13),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                            const SizedBox(height: 28),
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: AppColors.primaryGradient,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: ElevatedButton(
                                  onPressed: _loading ? null : _register,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                  ),
                                  child: _loading
                                      ? const SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                              color: Colors.white, strokeWidth: 2))
                                      : const Text(
                                          'DAFTAR SEKARANG',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                                        ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
