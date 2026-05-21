import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() =>
      _AccountScreenState();
}

class _AccountScreenState
    extends State<AccountScreen> {

  final supabase = Supabase.instance.client;

  String email = '-';
  String nama = '-';
  String role = 'User';

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {

    final user = supabase.auth.currentUser;

    if (user != null) {

      final userEmail =
          user.email ?? '-';

      setState(() {

        email = userEmail;

        nama =
            userEmail.split('@').first;

        role =
            user.userMetadata?['role']
                ?? 'User';
      });
    }
  }

  // ── Logout Dialog ─────────────────────────────
  void _showLogoutDialog() {

    showDialog(
      context: context,

      builder: (ctx) => AlertDialog(

        shape: RoundedRectangleBorder(
          borderRadius:
          BorderRadius.circular(16),
        ),

        title: const Text(
          'Logout',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        content: const Text(
          'Apakah kamu yakin ingin keluar dari aplikasi?',
        ),

        actions: [

          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
            },
            child: const Text(
              'Batal',
              style: TextStyle(
                color: Colors.grey,
              ),
            ),
          ),

          ElevatedButton(

            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,

              shape: RoundedRectangleBorder(
                borderRadius:
                BorderRadius.circular(8),
              ),
            ),

            onPressed: () async {

              Navigator.pop(ctx);

              await supabase.auth.signOut();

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

  Widget buildField(
      String label,
      String value,
      ) {

    return Container(

      width: double.infinity,

      margin: const EdgeInsets.only(
        bottom: 16,
      ),

      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 20,
      ),

      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius:
        BorderRadius.circular(22),

        boxShadow: [
          BoxShadow(
            color:
            Colors.black.withOpacity(
              0.03,
            ),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [

          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E1E1E),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
      const Color(0xFFF4F7F7),

      appBar: AppBar(

        backgroundColor:
        const Color(0xFF2CB5B4),

        elevation: 0,

        toolbarHeight: 70,

        centerTitle: false,

        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 22,
          ),
          onPressed: () =>
              Navigator.pop(context),
        ),

        title: const Text(
          'Akun',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight:
            FontWeight.w700,
          ),
        ),
      ),

      body: SingleChildScrollView(

        padding: const EdgeInsets.all(24),

        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [

            // ── PROFILE HEADER ─────────────────────
            Center(
              child: Column(
                children: [

                  Container(

                    width: 100,
                    height: 100,

                    decoration: const BoxDecoration(
                      color: Color(0xFF2CB5B4),
                      shape: BoxShape.circle,
                    ),

                    child: Center(
                      child: Text(

                        nama.isNotEmpty
                            ? nama[0]
                            .toUpperCase()
                            : 'U',

                        style: const TextStyle(
                          fontSize: 40,
                          fontWeight:
                          FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  Text(
                    nama,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight:
                      FontWeight.bold,
                      color:
                      Color(0xFF1E1E1E),
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    email,
                    style: TextStyle(
                      fontSize: 15,
                      color:
                      Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // ── TITLE ─────────────────────────────
            const Text(
              'Informasi Akun',
              style: TextStyle(
                fontSize: 22,
                fontWeight:
                FontWeight.bold,
                color: Color(0xFF1E1E1E),
              ),
            ),

            const SizedBox(height: 22),

            // ── FIELD ─────────────────────────────
            buildField('Email', email),

            buildField('Nama', nama),

            buildField('Role', role),

            const SizedBox(height: 12),

            // ── MENU CARD ─────────────────────────
            Container(

              decoration: BoxDecoration(
                color: Colors.white,

                borderRadius:
                BorderRadius.circular(
                  22,
                ),

                boxShadow: [
                  BoxShadow(
                    color:
                    Colors.black.withOpacity(
                      0.03,
                    ),
                    blurRadius: 10,
                    offset: const Offset(
                      0,
                      4,
                    ),
                  ),
                ],
              ),

              child: Column(
                children: [

                  // GANTI PASSWORD
                  ListTile(

                    contentPadding:
                    const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 4,
                    ),

                    leading: const Icon(
                      Icons.lock_outline,
                      color:
                      Color(0xFF2CB5B4),
                    ),

                    title: const Text(
                      'Ganti Password',
                      style: TextStyle(
                        fontWeight:
                        FontWeight.w600,
                      ),
                    ),

                    trailing: const Icon(
                      Icons.chevron_right,
                    ),

                    onTap: () {

                      Navigator.pushNamed(
                        context,
                        '/change-password',
                      );
                    },
                  ),

                  Divider(
                    height: 1,
                    color:
                    Colors.grey.shade200,
                  ),

                  // LOGOUT
                  ListTile(

                    contentPadding:
                    const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 4,
                    ),

                    leading: const Icon(
                      Icons.logout,
                      color: Colors.red,
                    ),

                    title: const Text(
                      'Logout',
                      style: TextStyle(
                        fontWeight:
                        FontWeight.w600,
                      ),
                    ),

                    trailing: const Icon(
                      Icons.chevron_right,
                    ),

                    onTap: () {
                      _showLogoutDialog();
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}