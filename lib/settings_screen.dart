import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'account_screen.dart';
import 'notification_settings.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _activeEnvironment = 'Hall Atas';

  // ── Logout Dialog ──────────────────────────────────────────────────────────
  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Logout', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('Apakah kamu yakin ingin keluar dari aplikasi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              await Supabase.instance.client.auth.signOut();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                      (route) => false,
                );
              }
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }


  void _showEnvironmentSheet() {

    final List<String> lokasiList = [
      'Hall Atas',
      'Hall Bawah',
      'Peron 1',
      'Peron 2',
      'Area Gate',
    ];

    showModalBottomSheet(

      context: context,

      shape: const RoundedRectangleBorder(
        borderRadius:
        BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),

      builder: (_) => Padding(

        padding:
        const EdgeInsets.fromLTRB(
          20,
          20,
          20,
          30,
        ),

        child: Column(

          mainAxisSize: MainAxisSize.min,

          crossAxisAlignment:
          CrossAxisAlignment.start,

          children: [

            // HANDLE BAR
            Center(
              child: Container(
                width: 40,
                height: 4,

                margin:
                const EdgeInsets.only(
                  bottom: 16,
                ),

                decoration: BoxDecoration(
                  color: Colors.grey.shade300,

                  borderRadius:
                  BorderRadius.circular(
                    10,
                  ),
                ),
              ),
            ),

            const Text(
              'Daftar Lokasi Sensor',

              style: TextStyle(
                fontWeight:
                FontWeight.bold,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 12),

            ...lokasiList.map(

                  (lokasi) => ListTile(

                contentPadding:
                EdgeInsets.zero,

                leading: const Icon(
                  Icons.location_on_outlined,

                  color:
                  Color(0xFF00897B),
                ),

                title: Text(lokasi),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF2F6F6),
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        children: [

          // ── Card 1: Notifikasi, Kelola, Lingkungan Aktif ───────────────────
          _SettingsCard(
            children: [
              _SettingsTile(
                icon: Icons.notifications_outlined,
                title: 'Notifikasi Paparan Tinggi',
                onTap: () {

                  Navigator.push(
                    context,

                    MaterialPageRoute(
                      builder: (_) =>
                      const NotificationSettingsPage(),
                    ),
                  );
                },
              ),
              _SettingsDivider(),
              _SettingsTile(
                icon: Icons.location_on_outlined,
                title: 'Lingkungan Aktif',
                subtitle: _activeEnvironment,
                onTap: _showEnvironmentSheet,
              ),
            ],
          ),

          const SizedBox(height: 12),

          // ── Card 2: Akun, Password, Mode Tampilan ─────────────────────────
          _SettingsCard(
            children: [
              _SettingsTile(
                icon: Icons.person_outline,
                title: 'Akun',
                onTap: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                      builder: (_) => const AccountScreen(),
                  ));
                  },
              ),
              _SettingsDivider(),
              _SettingsTile(
                icon: Icons.lock_outline,
                title: 'Ganti Password',
                onTap: () {
                  Navigator.pushNamed(context, '/change-password');
                },
              ),

          const SizedBox(height: 12),

          // ── Card 3: Logout ─────────────────────────────────────────────────
          _SettingsCard(
            children: [
              _SettingsTile(
                icon: Icons.logout,
                title: 'Logout',
                iconColor: Colors.red,
                titleColor: Colors.red,
                showArrow: false,
                onTap: _showLogoutDialog,
              ),
            ],
          ),

        ],
      ),
    ]));
  }
}

// ─── Widget: Card Pembungkus ──────────────────────────────────────────────────
class _SettingsCard extends StatelessWidget {
  final List<Widget> children;

  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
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
      child: Column(children: children),
    );
  }
}

// ─── Widget: Tile Item ────────────────────────────────────────────────────────
class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Color? iconColor;
  final Color? titleColor;
  final bool showArrow;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.iconColor,
    this.titleColor,
    this.showArrow = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            // Icon
            Icon(
              icon,
              color: iconColor ?? const Color(0xFF00897B),
              size: 22,
            ),
            const SizedBox(width: 14),

            // Title & Subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: titleColor ?? Colors.black87,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ],
              ),
            ),

            // Arrow
            if (showArrow)
              const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
          ],
        ),
      ),
    );
  }
}

// ─── Widget: Divider antar Tile ───────────────────────────────────────────────
class _SettingsDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Divider(
      height: 1,
      indent: 52,
      endIndent: 16,
      color: Color(0xFFEEEEEE),
    );
  }
}