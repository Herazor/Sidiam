import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState
    extends State<ChangePasswordScreen> {

  final supabase = Supabase.instance.client;

  bool _isLoading = false;

  Future<void> _sendResetPassword() async {
    final user = supabase.auth.currentUser;

    if (user == null || user.email == null) {
      _showSnackbar(
        'Email user tidak ditemukan!',
        isError: true,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await supabase.auth.resetPasswordForEmail(
        user.email!,
        redirectTo: 'myapp://reset-password',
      );

      _showSnackbar(
        'Link reset password berhasil dikirim ke email!',
      );
    } on AuthException catch (e) {
      _showSnackbar(e.message, isError: true);
    } catch (e) {
      _showSnackbar(
        'Terjadi kesalahan, coba lagi!',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showSnackbar(
      String message, {
        bool isError = false,
      }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
        isError
            ? const Color(0xFFFF6B6B)
            : const Color(0xFF2AACAC),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final email =
        supabase.auth.currentUser?.email ?? '-';

    return Scaffold(
      backgroundColor: const Color(0xFFEAF4F4),

      appBar: AppBar(
        backgroundColor: const Color(0xFF2CB5B4),
        elevation: 0,
        toolbarHeight: 70,
        centerTitle: false,

        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 22,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),

        title: const Text(
          'Reset Password',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [

            const SizedBox(height: 30),

            const Icon(
              Icons.email_outlined,
              size: 80,
              color: Color(0xFF2AACAC),
            ),

            const SizedBox(height: 20),

            const Text(
              'Reset Password',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              'Link reset password akan dikirim ke:\n$email',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed:
                _isLoading
                    ? null
                    : _sendResetPassword,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                  const Color(0xFF2AACAC),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius.circular(14),
                  ),
                ),
                child:
                _isLoading
                    ? const CircularProgressIndicator(
                  color: Colors.white,
                )
                    : const Text(
                  'Kirim Link Reset Password',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight:
                    FontWeight.bold,
                    color: Colors.white,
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