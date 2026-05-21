import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SideBar extends StatefulWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;

  const SideBar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  State<SideBar> createState() => _SideBarState();
}

class _SideBarState extends State<SideBar> {
  final supabase = Supabase.instance.client;
  String _email = '';
  String _role = '';

  @override
  void initState() {
    super.initState();
    _fetchUserInfo();
  }

  Future<void> _fetchUserInfo() async {
    try {
      final user = supabase.auth.currentUser;
      if (user != null) {
        final data = await supabase
            .from('users')
            .select('email, role')
            .eq('id', user.id)
            .single();

        setState(() {
          _email = data['email'] ?? '';
          _role = data['role'] ?? 'user';
        });
      }
    } catch (e) {
      setState(() {
        _email = supabase.auth.currentUser?.email ?? '';
      });
    }
  }

  String _getInitials(String email) {
    if (email.isEmpty) return '?';
    final parts = email.split('@')[0];
    if (parts.length >= 2) return parts.substring(0, 2).toUpperCase();
    return parts.substring(0, 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 24),
            decoration: const BoxDecoration(
              color: Color(0xFF2AACAC),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      _getInitials(_email),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Email
                Text(
                  _email.isEmpty ? 'Loading...' : _email,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),

                // Role badge
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _role == 'admin' ? 'Administrator' : 'User',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // App name
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF4F4),
              border: Border(
                bottom: BorderSide(
                    color: Colors.grey.withOpacity(0.1), width: 1),
              ),
            ),
            child: const Row(
              children: [
                Icon(Icons.sensors, color: Color(0xFF2AACAC), size: 18),
                SizedBox(width: 8),
                Text(
                  'SIDIAM - Noise Monitoring',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF2AACAC),
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Menu items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _MenuItem(
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home,
                  title: 'Dashboard',
                  isSelected: widget.selectedIndex == 0,
                  onTap: () {
                    widget.onItemSelected(0);
                    Navigator.pop(context);
                  },
                ),
                _MenuItem(
                  icon: Icons.graphic_eq_outlined,
                  activeIcon: Icons.graphic_eq,
                  title: 'Monitoring',
                  isSelected: widget.selectedIndex == 1,
                  onTap: () {
                    widget.onItemSelected(1);
                    Navigator.pop(context);
                  },
                ),
                _MenuItem(
                  icon: Icons.history_outlined,
                  activeIcon: Icons.history,
                  title: 'Riwayat',
                  isSelected: widget.selectedIndex == 2,
                  onTap: () {
                    widget.onItemSelected(2);
                    Navigator.pop(context);
                  },
                ),
                _MenuItem(
                  icon: Icons.settings_outlined,
                  activeIcon: Icons.settings,
                  title: 'Setelan',
                  isSelected: widget.selectedIndex == 3,
                  onTap: () {
                    widget.onItemSelected(3);
                    Navigator.pop(context);
                  },
                ),
                _MenuItem(
                  icon: Icons.help_outline,
                  activeIcon: Icons.help,
                  title: 'Bantuan',
                  isSelected: false,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/bantuan');
                  },
                ),

                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Divider(color: Color(0xFFEEEEEE)),
                ),

                // Tentang
                // Tentang
                _MenuItem(
                  icon: Icons.info_outline,
                  activeIcon: Icons.info,
                  title: 'Tentang Aplikasi',
                  isSelected: false,
                  onTap: () async {
                    Navigator.pop(context); // tutup drawer dulu
                    await Future.delayed(const Duration(milliseconds: 300));
                    if (context.mounted) {
                      showDialog(
                        context: context,
                        builder: (dialogContext) => AlertDialog(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20)),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.sensors,
                                  color: Color(0xFF2AACAC), size: 50),
                              const SizedBox(height: 12),
                              const Text(
                                'SIDIAM',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1A1A1A),
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'v1.0.0',
                                style: TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Sistem Informasi Deteksi Intensitas Akustik dan Monitoring — Stasiun Pondok Cina',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: 13, color: Colors.grey, height: 1.5),
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                '© 2026 KRL Library',
                                style: TextStyle(fontSize: 11, color: Colors.grey),
                              ),
                            ],
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(dialogContext),
                              child: const Text('Tutup',
                                  style: TextStyle(color: Color(0xFF2AACAC))),
                            ),
                          ],
                        ),
                      );
                    }
                  },
                )
              ],
            ),
          ),

          // Footer
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                    color: Colors.grey.withOpacity(0.1), width: 1),
              ),
            ),
            child: const Text(
              '© 2026 KRL Library • Noise Monitoring\nv1.0.0',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Menu Item ─────────────────────────────────────────────────────────────────
class _MenuItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.activeIcon,
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: isSelected
            ? const Color(0xFF2AACAC).withOpacity(0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(
          isSelected ? activeIcon : icon,
          color: isSelected ? const Color(0xFF2AACAC) : Colors.grey,
          size: 22,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight:
            isSelected ? FontWeight.w600 : FontWeight.normal,
            color: isSelected
                ? const Color(0xFF2AACAC)
                : const Color(0xFF1A1A1A),
          ),
        ),
        trailing: isSelected
            ? Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: const Color(0xFF2AACAC),
            borderRadius: BorderRadius.circular(2),
          ),
        )
            : null,
        onTap: onTap,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}