import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UpdatePasswordScreen extends StatefulWidget {
  const UpdatePasswordScreen({super.key});

  @override
  State<UpdatePasswordScreen> createState() =>
      _UpdatePasswordScreenState();
}

class _UpdatePasswordScreenState
    extends State<UpdatePasswordScreen> {

  final supabase = Supabase.instance.client;

  final passwordController =
  TextEditingController();

  final confirmController =
  TextEditingController();

  bool isLoading = false;
  bool obscure1 = true;
  bool obscure2 = true;

  Future<void> updatePassword() async {

    if (passwordController.text.isEmpty ||
        confirmController.text.isEmpty) {

      showMessage(
        'Semua field wajib diisi!',
        true,
      );

      return;
    }

    if (passwordController.text !=
        confirmController.text) {

      showMessage(
        'Password tidak sama!',
        true,
      );

      return;
    }

    if (passwordController.text.length < 6) {

      showMessage(
        'Password minimal 6 karakter!',
        true,
      );

      return;
    }

    setState(() => isLoading = true);

    try {

      await supabase.auth.updateUser(
        UserAttributes(
          password:
          passwordController.text.trim(),
        ),
      );

      showMessage(
        'Password berhasil diperbarui!',
        false,
      );

      if (mounted) {
        Navigator.pop(context);
      }
    } on AuthException catch (e) {

      showMessage(e.message, true);

    } catch (e) {

      showMessage(
        'Terjadi kesalahan!',
        true,
      );

    } finally {

      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  void showMessage(
      String msg,
      bool isError,
      ) {

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor:
        isError
            ? Colors.red
            : const Color(0xFF2CB5B4),
      ),
    );
  }

  Widget buildPasswordField({
    required String label,
    required TextEditingController controller,
    required bool obscure,
    required VoidCallback onToggle,
  }) {

    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [

        Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E1E1E),
          ),
        ),

        const SizedBox(height: 12),

        TextField(
          controller: controller,
          obscureText: obscure,

          decoration: InputDecoration(

            hintText: '••••••••',

            hintStyle: const TextStyle(
              color: Colors.grey,
            ),

            filled: true,
            fillColor: Colors.white,

            contentPadding:
            const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 20,
            ),

            suffixIcon: IconButton(
              icon: Icon(
                obscure
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: Colors.grey,
                size: 28,
              ),
              onPressed: onToggle,
            ),

            enabledBorder: OutlineInputBorder(
              borderRadius:
              BorderRadius.circular(22),
              borderSide: BorderSide(
                color: Colors.grey.shade300,
              ),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius:
              BorderRadius.circular(22),
              borderSide: const BorderSide(
                color: Color(0xFF2CB5B4),
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
      const Color(0xFFEFF7F7),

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

      body: SingleChildScrollView(

        padding: const EdgeInsets.all(24),

        child: Column(
          children: [

            const SizedBox(height: 28),

            // ICON
            Container(
              width: 120,
              height: 120,

              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(
                  0xFF2CB5B4,
                ).withOpacity(0.08),
              ),

              child: const Icon(
                Icons.lock_reset_rounded,
                size: 58,
                color: Color(0xFF2CB5B4),
              ),
            ),

            const SizedBox(height: 28),

            // TITLE
            const Text(
              'Buat Password Baru',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E1E1E),
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              'Password baru minimal 6 karakter.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 42),

            // CARD
            Container(

              width: double.infinity,

              padding: const EdgeInsets.all(24),

              decoration: BoxDecoration(
                color: Colors.white,

                borderRadius:
                BorderRadius.circular(30),

                boxShadow: [
                  BoxShadow(
                    color:
                    Colors.black.withOpacity(
                      0.04,
                    ),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),

              child: Column(
                children: [

                  buildPasswordField(
                    label: 'Password Baru',
                    controller:
                    passwordController,
                    obscure: obscure1,
                    onToggle: () {
                      setState(() {
                        obscure1 = !obscure1;
                      });
                    },
                  ),

                  const SizedBox(height: 24),

                  buildPasswordField(
                    label:
                    'Konfirmasi Password',
                    controller:
                    confirmController,
                    obscure: obscure2,
                    onToggle: () {
                      setState(() {
                        obscure2 = !obscure2;
                      });
                    },
                  ),

                  const SizedBox(height: 34),

                  SizedBox(

                    width: double.infinity,
                    height: 58,

                    child: ElevatedButton(

                      onPressed:
                      isLoading
                          ? null
                          : updatePassword,

                      style:
                      ElevatedButton.styleFrom(

                        backgroundColor:
                        const Color(
                          0xFF2CB5B4,
                        ),

                        elevation: 3,

                        shape:
                        RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(
                            20,
                          ),
                        ),
                      ),

                      child:
                      isLoading
                          ? const CircularProgressIndicator(
                        color:
                        Colors.white,
                      )
                          : const Text(
                        'Simpan Password Baru',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight:
                          FontWeight
                              .bold,
                          color:
                          Colors.white,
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
    );
  }
}