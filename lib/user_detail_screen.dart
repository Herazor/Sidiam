import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Taruh file ini di: lib/pages/user_detail_screen.dart
// Import di admin_screen.dart: import 'package:sidiam/pages/user_detail_screen.dart';

class UserDetailScreen extends StatefulWidget {
  final Map<String, dynamic> user;

  const UserDetailScreen({super.key, required this.user});

  @override
  State<UserDetailScreen> createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends State<UserDetailScreen> {
  final supabase = Supabase.instance.client;
  bool _isPasswordVisible = false;
  bool _isLoadingReset = false;
  bool _isLoadingDeactivate = false;
  String _lastLogin = '-';

  List<Map<String, dynamic>> _devices = [];
  bool _isLoadingDevices = true;


  @override
  void initState() {
    super.initState();
    _fetchDevices();
    _fetchLastLogin();
  }

  Future<void> _fetchDevices() async {
    try {
      final userId = widget.user['id'];
      final data = await supabase
          .from('devices')
          .select()
          .eq('user_id', userId);
      setState(() {
        _devices = List<Map<String, dynamic>>.from(data);
        _isLoadingDevices = false;
      });
    } catch (e) {
      setState(() => _isLoadingDevices = false);
    }
  }

  Future<void> _fetchLastLogin() async {
    try {
      final result = await supabase.rpc('get_user_last_login', params: {
        'user_id': widget.user['id'],
      });
      setState(() {
        _lastLogin = _formatDate(result as String?);
      });
    } catch (e) {
      setState(() => _lastLogin = '-');
    }
  }

  // ── Reset Password ─────────────────────────────────────────────────────────
  void _showResetPasswordDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Reset Password',
            style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text(
            'Kirim email reset password ke\n${widget.user['email']}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2AACAC),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              setState(() => _isLoadingReset = true);
              try {
                await supabase.auth.resetPasswordForEmail(
                  widget.user['email'],
                  redirectTo: 'io.supabase.noisemonitoring://login-callback/',
                );
                if (mounted) {
                  _showSnackbar('Email reset password berhasil dikirim', isError: false);
                }
              } catch (e) {
                if (mounted) {
                  _showSnackbar('Gagal mengirim email reset password');
                }
              }
              setState(() => _isLoadingReset = false);
            },
            child: const Text('Kirim'),
          ),
        ],
      ),
    );
  }

  // ── Hapus User ─────────────────────────────────────────────────────────────
  void _showDeactivateDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Hapus User',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
            'Apakah kamu yakin ingin menghapus user ${widget.user['email']}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              setState(() => _isLoadingDeactivate = true);
              try {
                await supabase.rpc('delete_user', params: {
                  'user_id': widget.user['id'],
                });
                if (mounted) {
                  _showSnackbar('User berhasil dihapus', isError: false);
                  Navigator.pop(context); // kembali ke halaman Users
                }
              } catch (e) {
                if (mounted) {
                  _showSnackbar('Gagal menghapus user');
                }
              }
              setState(() => _isLoadingDeactivate = false);
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _showSnackbar(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : const Color(0xFF2AACAC),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // ── Helper ─────────────────────────────────────────────────────────────────
  String _getInitials(String email) {
    final parts = email.split('@')[0];
    if (parts.length >= 2) return parts.substring(0, 2).toUpperCase();
    return parts.substring(0, 1).toUpperCase();
  }

  Color _getAvatarColor(String email) {
    final colors = [
      const Color(0xFF2AACAC),
      const Color(0xFF5C6BC0),
      const Color(0xFFEF5350),
      const Color(0xFFAB47BC),
      const Color(0xFF26A69A),
      const Color(0xFFEC407A),
    ];
    return colors[email.hashCode % colors.length];
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return '-';
    try {
      final dt = DateTime.parse(dateStr).toLocal();
      const months = [
        '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
        'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
      ];
      return '${dt.day} ${months[dt.month]} ${dt.year}, '
          '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return '-';
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = widget.user['email'] as String? ?? '-';
    final name = widget.user['full_name'] as String? ?? email.split('@')[0];
    final status = widget.user['status'] as String? ?? 'aktif';
    final role = widget.user['role'] as String? ?? 'user';
    final createdAt = _formatDate(widget.user['created_at'] as String?);
    final lastLogin = _lastLogin;
    final isActive = status.toLowerCase() == 'aktif';

    return Scaffold(
      backgroundColor: const Color(0xFFF2F6F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2AACAC),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Detail User',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: Colors.white),
            onPressed: () {
              // TODO: navigasi ke halaman edit user
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Color(0xFFFF6B6B)),
            onPressed: () {
              // TODO: hapus user
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── Header User ──────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Avatar
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: _getAvatarColor(email),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        _getInitials(email),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Nama & email
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          email,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Color(0xFF1A1A1A),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          name,
                          style: const TextStyle(
                              fontSize: 13, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),

                  // Status badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isActive
                          ? const Color(0xFFE8F5E9)
                          : const Color(0xFFFFEEEE),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isActive ? 'Aktif' : 'Nonaktif',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isActive ? Colors.green : Colors.red,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Informasi Akun ───────────────────────────────────────────────
            const Text(
              'Informasi Akun',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _InfoRow(label: 'Email', value: email),
                  _InfoDivider(),

                  // Password row dengan toggle visibility
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 120,
                          child: Text('Password',
                              style: TextStyle(
                                  fontSize: 13, color: Colors.grey)),
                        ),
                        Expanded(
                          child: Text(
                            _isPasswordVisible
                                ? (widget.user['password_hint'] ?? 'Tersimpan di sistem')
                                : '••••••••••',
                            style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF1A1A1A),
                                letterSpacing: 2),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _isPasswordVisible = !_isPasswordVisible;
                            });
                          },
                          child: Icon(
                            _isPasswordVisible
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: const Color(0xFF2AACAC),
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _InfoDivider(),

                  _InfoRow(
                      label: 'Status',
                      value: isActive ? 'Aktif' : 'Nonaktif',
                      valueColor:
                      isActive ? Colors.green : Colors.red),
                  _InfoDivider(),
                  _InfoRow(
                      label: 'Role',
                      value: role[0].toUpperCase() + role.substring(1)),
                  _InfoDivider(),
                  _InfoRow(label: 'Tanggal Daftar', value: createdAt),
                  _InfoDivider(),
                  _InfoRow(label: 'Terakhir Login', value: lastLogin),
                ],
              ),
            ),
            const SizedBox(height: 16),


            // ── Action Buttons ───────────────────────────────────────────────

            // Reset Password
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _isLoadingReset ? null : _showResetPasswordDialog,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF2AACAC), width: 1.5),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: _isLoadingReset
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Color(0xFF2AACAC)),
                )
                    : const Text(
                  'Reset Password',
                  style: TextStyle(
                    color: Color(0xFF2AACAC),
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Hapus User
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed:
                _isLoadingDeactivate ? null : _showDeactivateDialog,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red, width: 1.5),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: _isLoadingDeactivate
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.red),
                )
                    : const Text(
                  'Hapus User',
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// ─── Widget: Info Row ─────────────────────────────────────────────────────────
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                color: valueColor ?? const Color(0xFF1A1A1A),
                fontWeight: valueColor != null
                    ? FontWeight.w600
                    : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Widget: Divider ──────────────────────────────────────────────────────────
class _InfoDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Divider(
      height: 1,
      indent: 16,
      endIndent: 16,
      color: Color(0xFFEEEEEE),
    );
  }
}